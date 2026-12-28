#!/usr/bin/env bash
# Minimal end-to-end checks for the `scute` CLI: keygen round-trips for every
# algorithm, secret-file permissions, --force/symlink refusal, option handling,
# and the RSA-PKCS#1 PEM/DER verification path.
set -euo pipefail

scute="${1:?usage: scute_cli_test.sh <path-to-scute>}"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

fail() {
    echo "scute cli test: $*" >&2
    exit 1
}

run_expect_fail() {
    local expected="$1"
    shift
    local rc=0
    "$@" >"$tmpdir/stdout" 2>"$tmpdir/stderr" || rc=$?
    if [ "$rc" -ne "$expected" ]; then
        echo "scute cli test: expected rc=$expected, got rc=$rc: $*" >&2
        cat "$tmpdir/stderr" >&2
        exit 1
    fi
}

run_reject() {
    local rc=0
    "$@" >"$tmpdir/stdout" 2>"$tmpdir/stderr" || rc=$?
    if [ "$rc" -eq 0 ]; then
        echo "scute cli test: expected failure: $*" >&2
        exit 1
    fi
}

file_mode() {
    if stat -c '%a' "$1" >/dev/null 2>&1; then
        stat -c '%a' "$1"
    else
        stat -f '%Lp' "$1"
    fi
}

hex_len() {
    wc -c <"$1" | tr -d ' '
}

msg="$tmpdir/msg"
printf 'scute cli test\n' >"$msg"

# keygen round-trip for every algorithm, including the P-521 scalar that used
# to overflow the hex buffer. Secret files must be 0600.
for alg in x25519 p256 p384 p521 ed25519 ml-dsa-44 ml-dsa-65 ml-dsa-87; do
    prefix="$tmpdir/$alg"
    "$scute" keygen --alg "$alg" --out "$prefix" >/dev/null
    [ -s "$prefix.key" ] || fail "missing $alg key"
    [ -s "$prefix.pub" ] || fail "missing $alg public key"
    [ "$(file_mode "$prefix.key")" = "600" ] || fail "$alg key is not mode 600"

    case "$alg" in
        x25519)
            [ "$(hex_len "$prefix.key")" = 64 ] || fail "x25519 secret length"
            [ "$(hex_len "$prefix.pub")" = 64 ] || fail "x25519 public length"
            "$scute" dh --alg x25519 \
                --secret-file "$prefix.key" --peer-file "$prefix.pub" \
                --out "$tmpdir/x25519.shared"
            [ -s "$tmpdir/x25519.shared" ] || fail "x25519 dh produced no secret"
            [ "$(file_mode "$tmpdir/x25519.shared")" = "600" ] ||
                fail "x25519 shared secret is not mode 600"
            ;;
        p256 | p384 | p521 | ed25519)
            if [ "$alg" = p521 ]; then
                [ "$(hex_len "$prefix.key")" = 132 ] || fail "p521 secret length"
                [ "$(hex_len "$prefix.pub")" = 266 ] || fail "p521 public length"
            fi
            "$scute" sign --alg "$alg" --key-file "$prefix.key" --in "$msg" \
                --out "$tmpdir/$alg.sig"
            "$scute" verify --alg "$alg" --pub-file "$prefix.pub" \
                --sig "$tmpdir/$alg.sig" --in "$msg" >/dev/null
            ;;
        ml-dsa-*)
            "$scute" sign --alg "$alg" --key-file "$prefix.key" --in "$msg" \
                --out "$tmpdir/$alg.sig"
            "$scute" verify --alg "$alg" --pub-file "$prefix.pub" \
                --sig "$tmpdir/$alg.sig" --in "$msg" >/dev/null
            ;;
    esac
done

# Existing secret files are refused without --force and left untouched.
"$scute" keygen --alg ed25519 --out "$tmpdir/force" >/dev/null
cp "$tmpdir/force.key" "$tmpdir/force.key.before"
run_expect_fail 1 "$scute" keygen --alg ed25519 --out "$tmpdir/force"
cmp "$tmpdir/force.key" "$tmpdir/force.key.before" ||
    fail "existing key was overwritten without --force"
"$scute" keygen --alg ed25519 --out "$tmpdir/force" --force >/dev/null
[ "$(file_mode "$tmpdir/force.key")" = "600" ] ||
    fail "forced key is not mode 600"

# Symlinks are never followed, with or without --force.
printf 'do not touch\n' >"$tmpdir/target"
ln -s "$tmpdir/target" "$tmpdir/sym.key"
run_expect_fail 1 "$scute" keygen --alg ed25519 --out "$tmpdir/sym"
run_expect_fail 1 "$scute" keygen --alg ed25519 --out "$tmpdir/sym" --force
grep -q 'do not touch' "$tmpdir/target" || fail "symlink target was modified"

# key-encode --out derives the public key from the buried P-521 secret and
# writes its own 0600 secret file; the PEM pair signs and verifies.
"$scute" key-encode --alg p521 --secret-file "$tmpdir/p521.key" \
    --out "$tmpdir/enc521" >/dev/null
[ "$(file_mode "$tmpdir/enc521.key")" = "600" ] ||
    fail "key-encode key is not mode 600"
run_expect_fail 1 "$scute" key-encode --alg p521 \
    --secret-file "$tmpdir/p521.key" --out "$tmpdir/enc521"
"$scute" key-encode --alg p521 --secret-file "$tmpdir/p521.key" \
    --out "$tmpdir/enc521" --force >/dev/null
"$scute" sign --alg p521 --key-pem "$tmpdir/enc521.key" --in "$msg" \
    --out "$tmpdir/enc521.sig"
"$scute" verify --alg p521 --pub-pem "$tmpdir/enc521.pub" \
    --sig "$tmpdir/enc521.sig" --in "$msg" >/dev/null

# seal/open round-trip; open also protects its plaintext output.
key="$(printf '00%.0s' $(seq 1 32))"
"$scute" seal --alg aes-256-gcm --key "$key" --in "$msg" \
    --out "$tmpdir/box.bin" >/dev/null
"$scute" open --alg aes-256-gcm --key "$key" --in "$tmpdir/box.bin" \
    --out "$tmpdir/plain.txt" >/dev/null
cmp "$msg" "$tmpdir/plain.txt" || fail "seal/open round-trip"
[ "$(file_mode "$tmpdir/plain.txt")" = "600" ] ||
    fail "open plaintext is not mode 600"
run_expect_fail 1 "$scute" open --alg aes-256-gcm --key "$key" \
    --in "$tmpdir/box.bin" --out "$tmpdir/plain.txt"
"$scute" open --alg aes-256-gcm --key "$key" --in "$tmpdir/box.bin" \
    --out "$tmpdir/plain.txt" --force >/dev/null

# A 64 MiB - 1 plaintext produces a box over the plaintext size limit; open
# must still accept it.
if command -v truncate >/dev/null 2>&1; then
    truncate -s 67108863 "$tmpdir/big"
    "$scute" seal --alg aes-256-gcm --key "$key" --in "$tmpdir/big" \
        --out "$tmpdir/big.box" >/dev/null
    "$scute" open --alg aes-256-gcm --key "$key" --in "$tmpdir/big.box" \
        --out "$tmpdir/big.out" >/dev/null
    cmp "$tmpdir/big" "$tmpdir/big.out" || fail "64 MiB seal/open mismatch"
fi

# --pass-file reads a password without putting it in argv.
fixture_pass="$repo_root/src/fixtures/ec_p256_key_encrypted_pem"
printf 'crypto-test\n' >"$tmpdir/pass"
printf 'wrong\n' >"$tmpdir/wrongpass"
"$scute" key-inspect --key-pem "$fixture_pass" --pass crypto-test >/dev/null
"$scute" key-inspect --key-pem "$fixture_pass" --pass-file "$tmpdir/pass" >/dev/null
run_reject "$scute" key-inspect --key-pem "$fixture_pass" \
    --pass-file "$tmpdir/wrongpass"
run_expect_fail 2 "$scute" key-inspect --key-pem "$fixture_pass" \
    --pass crypto-test --pass-file "$tmpdir/pass"

# --context and --deterministic reject schemes that cannot honor them.
run_expect_fail 2 "$scute" sign --alg ed25519 --key-file "$tmpdir/ed25519.key" \
    --in "$msg" --context A --out "$tmpdir/ctx.sig"
run_expect_fail 2 "$scute" verify --alg ed25519 --pub-file "$tmpdir/ed25519.pub" \
    --sig "$tmpdir/ed25519.sig" --in "$msg" --context B
run_expect_fail 2 "$scute" sign --alg ml-dsa-44 --key-file "$tmpdir/ml-dsa-44.key" \
    --in "$msg" --deterministic --out "$tmpdir/det.sig"
"$scute" sign --alg ml-dsa-44 --key-file "$tmpdir/ml-dsa-44.key" \
    --in "$msg" --context ctx --out "$tmpdir/mlctx.sig"
"$scute" verify --alg ml-dsa-44 --pub-file "$tmpdir/ml-dsa-44.pub" \
    --sig "$tmpdir/mlctx.sig" --in "$msg" --context ctx >/dev/null
run_reject "$scute" verify --alg ml-dsa-44 --pub-file "$tmpdir/ml-dsa-44.pub" \
    --sig "$tmpdir/mlctx.sig" --in "$msg" --context other

# Failed stdout writes must not report success.
if [ -e /dev/full ]; then
    run_expect_fail 1 sh -c 'exec "$1" rand --bytes 32 > /dev/full' sh "$scute"
    run_expect_fail 1 sh -c 'exec "$1" keygen --alg ed25519 > /dev/full' sh "$scute"
fi

# --seconds overflow is a usage error.
run_expect_fail 2 "$scute" speed --seconds 18446744073709551615

# Certificate CN/SAN validation and 0600 key file.
run_expect_fail 2 "$scute" cert self-signed --out "$tmpdir/badcert" \
    --san 'dns:http://a/b'
run_expect_fail 2 "$scute" cert self-signed --out "$tmpdir/badcert" \
    --san 'dns:*:evil..x'
longcn="$(printf 'a%.0s' $(seq 1 65))"
run_expect_fail 2 "$scute" cert self-signed --out "$tmpdir/badcert" --cn "$longcn"
"$scute" cert self-signed --out "$tmpdir/cert" --cn example.com \
    --san 'dns:*.example.com' --san 'dns:example.com' --san 'ip:127.0.0.1' >/dev/null
[ "$(file_mode "$tmpdir/cert.key")" = "600" ] || fail "cert key is not mode 600"
[ -s "$tmpdir/cert.crt" ] || fail "cert not written"
run_expect_fail 1 "$scute" cert self-signed --out "$tmpdir/cert"
"$scute" cert self-signed --out "$tmpdir/cert" --force >/dev/null

# The certificate as an independent implementation reads it: a CA that is its
# own trust anchor, for server authentication only, with the requested names.
if command -v openssl >/dev/null 2>&1; then
    "$scute" cert self-signed --out "$tmpdir/cert" --force --cn example.com \
        --san 'dns:*.example.com' --san 'ip:127.0.0.1' >/dev/null
    verify() {
        openssl verify -x509_strict -check_ss_sig -CAfile "$tmpdir/cert.crt" \
            "$@" "$tmpdir/cert.crt" >/dev/null 2>&1
    }
    verify -purpose sslserver -verify_hostname a.example.com ||
        fail "openssl rejects the cert for a server"
    verify -purpose sslserver -verify_ip 127.0.0.1 || fail "openssl rejects the cert IP SAN"
    run_reject verify -purpose sslclient
    run_reject verify -verify_hostname other.test
    openssl x509 -in "$tmpdir/cert.crt" -noout -text >"$tmpdir/cert.txt"
    grep -q 'CA:TRUE' "$tmpdir/cert.txt" || fail "cert is not a CA"
    grep -q 'Subject Key Identifier' "$tmpdir/cert.txt" || fail "cert has no subject key id"
    grep -q 'Digital Signature, Certificate Sign' "$tmpdir/cert.txt" || fail "cert key usage"
    cmp <(openssl pkey -in "$tmpdir/cert.key" -pubout) \
        <(openssl x509 -in "$tmpdir/cert.crt" -noout -pubkey) || fail "cert key mismatch"
    cmp <(openssl x509 -in "$tmpdir/cert.crt" -outform DER) "$tmpdir/cert.crt.der" ||
        fail "PEM and DER certificates differ"
fi

# RSA-PKCS#1 verification routes SPKI through the library parser and accepts
# bare PKCS#1 outer forms, while rejecting mismatched PEM armor.
if command -v openssl >/dev/null 2>&1; then
    rsa_key="$repo_root/src/fixtures/rsa_pkcs1_key_pem"
    openssl dgst -sha256 -sign "$rsa_key" -out "$tmpdir/rsa.sig" "$msg"
    openssl rsa -in "$rsa_key" -pubout -out "$tmpdir/rsa_spki.pem" 2>/dev/null
    openssl rsa -in "$rsa_key" -RSAPublicKey_out \
        -out "$tmpdir/rsa_pkcs1.pem" 2>/dev/null
    openssl rsa -in "$rsa_key" -pubout -outform DER \
        -out "$tmpdir/rsa_spki.der" 2>/dev/null
    openssl rsa -in "$rsa_key" -RSAPublicKey_out -outform DER \
        -out "$tmpdir/rsa_pkcs1.der" 2>/dev/null
    "$scute" verify --alg rsa-pkcs1-sha256 --pub-pem "$tmpdir/rsa_spki.pem" \
        --sig "$tmpdir/rsa.sig" --in "$msg" >/dev/null
    "$scute" verify --alg rsa-pkcs1-sha256 --pub-pem "$tmpdir/rsa_pkcs1.pem" \
        --sig "$tmpdir/rsa.sig" --in "$msg" >/dev/null
    "$scute" verify --alg rsa-pkcs1-sha256 --pub-der "$tmpdir/rsa_spki.der" \
        --sig "$tmpdir/rsa.sig" --in "$msg" >/dev/null
    "$scute" verify --alg rsa-pkcs1-sha256 --pub-der "$tmpdir/rsa_pkcs1.der" \
        --sig "$tmpdir/rsa.sig" --in "$msg" >/dev/null
    sed 's/-----END PUBLIC KEY-----/-----END CERTIFICATE-----/' \
        "$tmpdir/rsa_spki.pem" >"$tmpdir/rsa_bad.pem"
    run_reject "$scute" verify --alg rsa-pkcs1-sha256 --pub-pem "$tmpdir/rsa_bad.pem" \
        --sig "$tmpdir/rsa.sig" --in "$msg"
    run_reject "$scute" key-inspect --pub-pem "$tmpdir/rsa_bad.pem"
    "$scute" key-inspect --pub-pem "$tmpdir/rsa_spki.pem" >/dev/null
fi

echo "scute CLI tests passed"
