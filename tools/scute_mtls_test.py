"""Issue fresh local credentials with scute. Check both TLS roles with OpenSSL."""

import ssl
import subprocess
import sys
from contextlib import chdir
from pathlib import Path
from tempfile import TemporaryDirectory

URI = "spiffe://example.org/ns/edge/sa/proxy"


def run(*args: str, status: int = 0, reason: bytes = b"") -> bytes:
    result = subprocess.run(
        args, stdin=subprocess.DEVNULL, capture_output=True, check=False
    )
    # Never echo child output. Only file names and public options enter argv.
    if result.returncode != status or reason not in result.stderr:
        raise AssertionError(
            f"{args}: expected {status} {reason!r}, got {result.returncode}"
        )
    return result.stdout


def check_keys() -> None:
    keys = set()
    for name in ("ca", "server", "client"):
        key = Path(f"{name}.key")
        if key.stat().st_mode & 0o777 != 0o600:
            raise AssertionError(f"{key} permissions")
        public = run("openssl", "pkey", "-in", str(key), "-pubout")
        cert = ("openssl", "x509", "-in", f"{name}.crt")
        if (
            public != run(*cert, "-noout", "-pubkey")
            or public != Path(f"{name}.pub").read_bytes()
        ):
            raise AssertionError(f"{name} key mismatch")
        keys.add(public)
        if run(*cert, "-outform", "DER") != Path(f"{name}.crt.der").read_bytes():
            raise AssertionError(f"{name} DER mismatch")
        text = b" ".join(run(*cert, "-noout", "-text").split())
        ca = name == "ca"
        constraints = b"CA:TRUE" if ca else b"CA:FALSE"
        if b"Basic Constraints: critical " + constraints not in text:
            raise AssertionError(f"{name} basic constraints")
        if (
            b"Key Usage: critical Digital Signature" not in text
            or (b"Certificate Sign" in text) != ca
        ):
            raise AssertionError(f"{name} key usage")
        if b"ASN1 OID: secp384r1" not in text or b"ecdsa-with-SHA384" not in text:
            raise AssertionError(f"{name} curve or signature")
        if (b"Extended Key Usage:" in text) == ca:
            raise AssertionError(f"{name} extended key usage")
    if len(keys) != 3:
        raise AssertionError("expected three distinct P-384 keys")


def handshake() -> None:
    # Memory BIOs exercise mutual authentication without a port or a trust store.
    server = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    client = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    for ctx, name in ((server, "server"), (client, "client")):
        ctx.load_cert_chain(f"{name}.crt", f"{name}.key")
        ctx.load_verify_locations("ca.crt")
        ctx.verify_mode = ssl.CERT_REQUIRED
        ctx.verify_flags |= ssl.VERIFY_X509_STRICT
    ci, co, si, so = (ssl.MemoryBIO() for _ in range(4))
    c = client.wrap_bio(ci, co, server_hostname="localhost")
    s = server.wrap_bio(si, so, server_side=True)
    for _ in range(10):
        done = 0
        for peer, outgoing, incoming in ((c, co, si), (s, so, ci)):
            try:
                peer.do_handshake()
                done += 1
            except ssl.SSLWantReadError:
                pass
            if outgoing.pending:
                incoming.write(outgoing.read())
        if done == 2:
            break
    else:
        raise AssertionError("mTLS handshake did not finish")
    for peer, expected in ((c, ("DNS", "localhost")), (s, ("URI", URI))):
        cert = peer.getpeercert()
        if not cert or cert.get("subjectAltName") != (expected,):
            raise AssertionError(f"peer SAN differs from {expected}")


def check(scute: str) -> None:
    run(scute, "cert", "ca", "--key", "p384", "--cn", "Test root", "--out", "ca")
    sign = (scute, "cert", "sign", "--key", "p384")
    server = ("--eku", "serverAuth", "--san", "dns:localhost")
    client = ("--eku", "clientAuth", "--san", f"uri:{URI}")
    ca = ("--ca", "ca.crt", "--ca-key", "ca.key")
    run(*sign, *ca, *server, "--cn", "not-localhost", "--out", "server")
    run(*sign, "--ca", "ca.crt.der", "--ca-key", "ca.key", *client, "--out", "client")
    check_keys()
    verify = (
        "openssl",
        "verify",
        "-trusted",
        "ca.crt",
        "-x509_strict",
        "-check_ss_sig",
    )
    run(*verify, "-purpose", "sslserver", "-verify_hostname", "localhost", "server.crt")
    run(*verify, "-purpose", "sslclient", "client.crt")
    for role, leaf in (("sslclient", "server.crt"), ("sslserver", "client.crt")):
        run(
            *verify,
            "-purpose",
            role,
            leaf,
            status=2,
            reason=b"unsuitable certificate purpose",
        )
    run(*verify, "-verify_hostname", "wrong.example", "server.crt", status=2)
    handshake()

    bad = (*sign, "--out", "bad")
    run(
        *bad,
        *client,
        "--ca",
        "ca.crt",
        "--ca-key",
        "server.key",
        status=1,
        reason=b"IssuerKeyMismatch",
    )
    run(
        *bad,
        *client,
        "--ca",
        "server.crt",
        "--ca-key",
        "server.key",
        status=1,
        reason=b"InvalidIssuer",
    )
    run(*bad, *ca, "--eku", "clientAuth", "--san", "uri:relative", status=2)
    run(*bad, *ca, *client, "--eku", "serverAuth", status=2)
    run(*bad, *ca, "--san", "dns:localhost", status=2)
    run(*bad, *server, "--ca", "ca.crt", status=2)
    run(*sign, *ca, *server, "--out", "ca", status=1)
    if list(Path.cwd().glob("bad.*")):
        raise AssertionError("rejected input left output files")
    # A collision at the last file must not leave a partial key pair.
    Path("taken.crt.der").symlink_to("ca.crt.der")
    run(*sign, *ca, *client, "--out", "taken", status=1)
    if sorted(Path.cwd().glob("taken.*")) != [Path.cwd() / "taken.crt.der"]:
        raise AssertionError("partial leaf files after a collision")
    check_keys()


if __name__ == "__main__":
    binary = Path(sys.argv[1]).resolve(strict=True)
    with TemporaryDirectory() as tmp, chdir(tmp):
        check(str(binary))
    print(
        "scute P-384 mTLS: chains, roles, keys, SANs, handshake, and rejections passed"
    )
