//! Representative Wycheproof v1 RSA verification vectors (#10).
//!
//! Each case cites its upstream JSON file and tcId. Valid signatures must
//! verify; invalid and acceptable-with-strict-DER cases must all reject.

const std = @import("std");
const print = std.debug.print;
const testing = std.testing;

const fixtures = @import("fixtures");

const rsa = @import("rsa.zig");

const Algorithm = enum { pkcs1, pss };
const Case = struct {
    tc_id: u32,
    msg: []const u8,
    sig: []const u8,
    valid: bool,
    comment: []const u8,
};

fn runVectors(
    comptime Hash: type,
    comptime algorithm: Algorithm,
    comptime source: []const u8,
    comptime key_hex: []const u8,
    comptime cases: []const Case,
) !void {
    const key_der = fixtures.hex(key_hex);
    const key: rsa.PublicKey = try .fromDer(&key_der);
    for (cases) |case| {
        var msg_buf: [128]u8 = undefined;
        const msg = try std.fmt.hexToBytes(&msg_buf, case.msg);
        var sig_buf: [513]u8 = undefined;
        const sig = try std.fmt.hexToBytes(&sig_buf, case.sig);
        const result = switch (algorithm) {
            .pkcs1 => key.verifyPkcs1(Hash, msg, sig),
            .pss => key.verifyPss(Hash, msg, sig),
        };
        if (case.valid) {
            try result;
            try testing.expectError(error.InvalidEncoding, switch (algorithm) {
                .pkcs1 => key.verifyPkcs1(Hash, msg, sig[0 .. sig.len - 1]),
                .pss => key.verifyPss(Hash, msg, sig[0 .. sig.len - 1]),
            });
        } else {
            result catch continue;
            print("accepted Wycheproof {s} tcId {d}: {s}\n", .{
                source,
                case.tc_id,
                case.comment,
            });
            return error.AcceptedInvalidSignature;
        }
    }
}

// Source: tests/fixtures/wycheproof/rsa_signature_2048_sha256_test.json in baskingspot/tls.
const pkcs1_sha256_cases = [_]Case{
    .{
        .tc_id = 1,
        .valid = true,
        .comment = "valid signature",
        .msg = "",
        .sig = "840f5dac53106dd1f9c57219224cf51289290c42f20466875ba8e830ac5690e5" ++
            "41536fcc8ab03b731f82bf66d83f194e" ++
            "7e180b3963ec7a2f3f7904a7ce49aed47da4d4b79421eaf937d301b3e6961692" ++
            "97b797c32c076a12be4de0b58e003c51" ++
            "23051a84a10c62f8dac2f42a8640008eb3c7cccd6760ff5b51b6897639225828" ++
            "45f048fb8150e5a7a6ca2eccc7bdc853" ++
            "49ad5b26c52137a79fa3fe5c29ab5cd7615013219c1941b6708e9c3c23feff5f" ++
            "ebaf0c8ebca5750b54e3e6e99a3e876b" ++
            "396f27860b7f3ec4e9191703c6332d944f6f69751167680c79c4f6b57f1cc875" ++
            "5d24b6ec158ccdbacdb23107a33cb6b3" ++
            "32516c13274d1f9dccc21dced869e486",
    },
    .{
        .tc_id = 8,
        .valid = false,
        .comment = "Missing NULL in the ASN encoding",
        .msg = "313233343030",
        .sig = "095dad1fd82bcd36652a381b7f4dd656bd89b40aa58b56da4f6aa8247874b935" ++
            "e65d2b86752d537df7103884d39dd9ad" ++
            "3d65f87404526b09094c5615c6249979b0dc58d2199ae8696a5b76b4bb03eaf0" ++
            "8c2ab6aec686c6b1b289c9b44f648bd3" ++
            "0cb1ac6a64a73d68e59cd05e7aa1b780f4bfd7b83dfe3b884ec11821a93dc5bb" ++
            "b47a00eea4557b6b96b5656276001f1f" ++
            "295ddbbbc511a99b9a665b9c2674c8af0d812286d0be3ce74817ba2cad283757" ++
            "de35dfb149f2835f60cb03ff155524a5" ++
            "7f78b148feceb84cd20b0ae22e3e48f433fbd9bfd60be8afec93165ee0310be9" ++
            "61d3695f309d031320c830aa6ba08b5a" ++
            "51d943797097c57630be391bd23736cc",
    },
    .{
        .tc_id = 9,
        .valid = false,
        .comment = "length of digestInfo uses long form encoding",
        .msg = "313233343030",
        .sig = "8a0e82d4f334aca72a718b6f8f643f69c6048d619d5eba71263a5d2d3ac7a7af" ++
            "133b780c7595ca2c982c006e861948f5" ++
            "43cd0210c758691f9626842c25de2843ea314ca8eff285d47e0cffa54180af41" ++
            "6004017034962a80a5959c3d3f1bfc15" ++
            "4a4824462a93c014f6dfe920824f414a6e30e0e5944d480b99949ec7bf64c4a7" ++
            "461575933b17d7d6b0178b5192392ace" ++
            "3ed8469e8ac1dacae51ad5d3ad73dcb213e056d04596e64d8c0703def3110c7c" ++
            "ecc93ba8ac8059f0f3d66b89d8712c62" ++
            "b41d407e4b4a104f4569558b0290c213cad6d0653898b9df8f4a453ab07d13bf" ++
            "b7598d505abbd0c4987e4f1ac66e1a52" ++
            "3e113e370ab7cf990f0cc63f50f4f0a4",
    },
    .{
        .tc_id = 21,
        .valid = false,
        .comment = "removing digestInfo",
        .msg = "313233343030",
        .sig = "498209f59a0679a1f926eccf3056da2cba553d7ab3064e7c41ad1d739f038249" ++
            "f02f5ad12ee246073d101bc3cdb563e8" ++
            "b6be61562056422b7e6c16ad53deb12af5de744197753a35859833f41bb59c65" ++
            "97f3980132b7478fd0b95fd27dfad64a" ++
            "20fd5c25312bbd41a85286cd2a83c8df5efa0779158d01b0747ff165b055eb28" ++
            "80ea27095700a295593196d8c5922cf6" ++
            "aa9d7e29b5056db5ded5eb20aeb31b8942e26b15a5188a4934cd7e39cfe379a1" ++
            "97f49a204343a493452deebca436ee61" ++
            "4f4daf989e355544489f7e69ffa8ccc6a1e81cf0ab33c3e6d7591091485a6a31" ++
            "bda3b33946490057b9a3003d3fd9daf7" ++
            "c4778b43fd46144d945d815f12628ff4",
    },
};
const pkcs1_sha256_key =
    "3082010a0282010100a2b451a07d0aa5f96e455671513550514a8a5b462ebef7" ++
    "17094fa1fee82224e637f9746d3f7caf" ++
    "d31878d80325b6ef5a1700f65903b469429e89d6eac8845097b5ab393189db92" ++
    "512ed8a7711a1253facd20f79c15e824" ++
    "7f3d3e42e46e48c98e254a2fe9765313a03eff8f17e1a029397a1fa26a8dce26" ++
    "f490ed81299615d9814c22da610428e0" ++
    "9c7d9658594266f5c021d0fceca08d945a12be82de4d1ece6b4c03145b5d3495" ++
    "d4ed5411eb878daf05fd7afc3e09ada0" ++
    "f1126422f590975a1969816f48698bcbba1b4d9cae79d460d8f9f85e7975005d" ++
    "9bc22c4e5ac0f7c1a45d12569a62807d" ++
    "3b9a02e5a530e773066f453d1f5b4c2e9cf7820283f742b9d50203010001";

test "Wycheproof pkcs1_sha256 representative vectors" {
    try runVectors(
        std.crypto.hash.sha2.Sha256,
        .pkcs1,
        "rsa_signature_2048_sha256_test.json",
        pkcs1_sha256_key,
        &pkcs1_sha256_cases,
    );
}

// Source: tests/fixtures/wycheproof/rsa_signature_3072_sha384_test.json in baskingspot/tls.
const pkcs1_sha384_cases = [_]Case{
    .{
        .tc_id = 1,
        .valid = true,
        .comment = "valid signature",
        .msg = "",
        .sig = "473432cf11b6f96b1dd41e1742ace21cd10e8dad89a3e00ec68f3b45411059d0" ++
            "bbc6c8a3f077bfb4b12da60aca86dd85" ++
            "6934061aa8e4c3221a019b7ed3d4e70ed8bf53fa140d3c31877a135a6ae140e0" ++
            "21bea9408ee61fe7f32e60cd18932282" ++
            "b1aef1019f9a39789cb48991e535568b55eb26cf96e9bab35d03121f6be9f0d6" ++
            "5079b064cff923edb5639cf08f48ecae" ++
            "c0670ab37b03e4cc2e604582e1cccef79f262c8b3d146887303c542ae7c455b0" ++
            "f68e882c5e2259ecd9f76cd3706e9894" ++
            "766089b267ed3bdec29df5b57e6a6f8deff21e093ce611724ba1012cf63aa2c6" ++
            "2e7267af4b1df5ef030e6cba7b217d46" ++
            "fe43fab255f41ce086bec5e4f604718c95acdbd5c56bf8b68541ac0dde0a5e0f" ++
            "2336ea608864abdc5324b29b9f7bd35c" ++
            "514373efde38bb593b8d4b249535984662bf4b397b2a584ca15624416537320f" ++
            "def81133d6038edd99ee19af9567c9fa" ++
            "536474effa925555c9c2fcea525fe2da935b791ec1d7d3bde33a58f80dd1e587" ++
            "e1c433239c65332e94d66d3c79bfd190",
    },
    .{
        .tc_id = 8,
        .valid = false,
        .comment = "Missing NULL in the ASN encoding",
        .msg = "313233343030",
        .sig = "3b1a01f69afa77d96c1b7bfdff94d58e346746f3712b2bf2705d771b6ee082c7" ++
            "dd9d2c8a87de6a684177edd8038ea1b9" ++
            "bfdd6722a1453d68204e4d6effa584a1b9520561982f0181f102de2d62108418" ++
            "778b4976b4933a79c6a981bd48f84711" ++
            "a3f7cc26ddbf06c59aa669d56d60a741407f86e6a645dbdb1f7927dbc0acf996" ++
            "736899dd9aa367ec7bb157ed121da15f" ++
            "25bb21807293ccf6d3a66e18713d80763cd153cdef58b1e6e31b348cc514b8f2" ++
            "d357d14af7cbaae39993d7871bbd0cb9" ++
            "c136936b292dd368ef1d826000d3ca13ab48b659d231c95c02163d2e11e33152" ++
            "e69f6f3f08694918d89f9a04ad6a01c0" ++
            "887309654a4ea8a848422dc924f990cb65ba2550ce166b6a001cce4767a3f1cc" ++
            "e74649876624d2a1111436a9a6b06dfd" ++
            "bafeaf329886d5e7482ce3e81a33b69a9fa7d82981aabd81c2650c3c2b34778f" ++
            "99efa2d3843b386c24377fe17483c490" ++
            "a63c6896212f8beeeee04a3959eeef47a00fec8061845d84fe7d7afa206074b4" ++
            "1ff001be315a7e32c2cfabdc861eec45",
    },
    .{
        .tc_id = 9,
        .valid = false,
        .comment = "length of digestInfo uses long form encoding",
        .msg = "313233343030",
        .sig = "7835e135188e97973f3cd0a05a102e888fa51ce232062c9856d134b30ff32b51" ++
            "3093e07b7571b251f5b3618364b830b1" ++
            "af01169b0a19c203e079083c4ef85827f1a4095f0a6cfb9ea0c6ea4ad1bcbe27" ++
            "188f90b8c66a9ba0258d3baa49b97d0f" ++
            "8150370bbe9926e1471772f1f37dd85b37a5b9a4e15d32c02b427313407fa9ed" ++
            "693e0f444fc6f10dc1564072c360f9e5" ++
            "433fe985fa699860d6c9fc528aa82cd7b503854a975524b132eeed5f94015ed1" ++
            "b2d85d9dfc6b10b529e140bd611d316c" ++
            "b54f31f9d7d06b6deef9b63519c14ffe3d9694077bd0bbb3482b09a490b10ca2" ++
            "c6b510532f38dc2bfce51cfbf2ff8a43" ++
            "181fe2852e6876b760558129c3066a4f2f6e0f2f4e95c85f40ccdd81e795d5d2" ++
            "987c92013d542d99764bd0cac97024ad" ++
            "acefc81ce89b36311ec4ee304b2307cf1e10d1f171f0ce7413cc03d5bd2c2233" ++
            "e0f80d98034e91d8b575e1ecab76d708" ++
            "c0899f27bfa1fee102e9a5f393ad18293d3ba93c7af3bb62e17311e79e02214d" ++
            "c9b62a85e6fe270be98a72391ba14e18",
    },
    .{
        .tc_id = 21,
        .valid = false,
        .comment = "removing digestInfo",
        .msg = "313233343030",
        .sig = "169a1d69376ce5e37f7ddb7996c66a6a0bcaefac6e41193cf6b1c15308ac9fcd" ++
            "bb68bce602aabb18d94b458302c7f961" ++
            "10eddad9c61844428513f10d5b82fa8a685b756bd2ae1e2c7a94da573f4bbdbc" ++
            "c49c965748bebbbd94fb0ee74944cd27" ++
            "2da81ee3af6f747095d92562c0cb37eeeaeb24ccaab9bac22302c46c7846891f" ++
            "5de1286a16a1bdf4dcf78b4f94795890" ++
            "ab84b5a232e5a21b74e72d5d8897858897201d3db3a7f5a0c3da6eb6465975da" ++
            "790a8271619ecf2f8b14fe5ed986441f" ++
            "c8c26e506f408699b8d100bb2d9dc7515c114d9845e6f29a306800307b50fb49" ++
            "31a249f47dae58756e132684ae1ed619" ++
            "8f88179c5c97d3edfcf76d87931cc9012b23d9efd4d2f330d549eb7b30ac7e00" ++
            "b67f39c8e35268df5f12f163e3f7c459" ++
            "41fdf746a653144a3dc2fab365d527b2b270c185e020545eea07efc6baf00049" ++
            "addcd83874787a3fc986a571c0c11a4c" ++
            "7232b54a438be0332589ecb598348d0a1dc13fc931122cbfd8eb4d286beda183" ++
            "291e713ca1b872d8b831909fbc033b77",
    },
};
const pkcs1_sha384_key =
    "3082018a0282018100a07887f373378196b0b748cdf31c14735ccfa0f117acaf" ++
    "daa21fde4b6e7559390b834e7b92e9e1" ++
    "cc9d49fc0fe6cfb60429652b4bf9a7768f71fc4271ca6fef4e431192ebdc9863" ++
    "0bfb94c5baf18b4cf7881d84483e4c44" ++
    "c22db15a9627705a0b42a26d6f3d6009aee0d2a71bedf4d4b0ee6b6fec2f16e1" ++
    "277ecaa3bdedba406473a476d1688df0" ++
    "fad1da795526c7e641981b4812b05b692d60c60b2bfa424c8b620f40dc9dba59" ++
    "e2c710e7ee750b3e134c1f71f4321068" ++
    "8aff17aaa41cdb5668753f0006b1cf951bc5951f4d89a31196985ea55c0966c3" ++
    "662bcfe4e4cd34f12e4afd7e5c4a1307" ++
    "39b1017d6a583882fd72db1a67418702c8b01353ccf75b7b93faec0e0be36211" ++
    "d5f2bd910e1552323711bbeb73858f89" ++
    "9cc1ec063ef67d88e0c699d5a689c52106f06e960f09d2a3cf84f53bbea2a473" ++
    "edf2e6e0176801d3fa1c2d358e1e5a26" ++
    "f646ac93796ec1fadc6991c0ec19c9dd90b25a2dd3bf73d2cf1eea8867f96caa" ++
    "5a2df54973acb2a2da0a1367ec74afbb" ++
    "968f517765238d17690203010001";

test "Wycheproof pkcs1_sha384 representative vectors" {
    try runVectors(
        std.crypto.hash.sha2.Sha384,
        .pkcs1,
        "rsa_signature_3072_sha384_test.json",
        pkcs1_sha384_key,
        &pkcs1_sha384_cases,
    );
}

// Source: tests/fixtures/wycheproof/rsa_signature_4096_sha512_test.json in baskingspot/tls.
const pkcs1_sha512_cases = [_]Case{
    .{
        .tc_id = 1,
        .valid = true,
        .comment = "valid signature",
        .msg = "",
        .sig = "9cd28bf41b99fa4df2852d86536257fe111f63f01815146c057dc3bda9b6633e" ++
            "49495d38822392b6b901e6ac69c4f096" ++
            "23a524e49246c3710c85a1957943d89c8399b0c2a649938bb07340f14c6981a0" ++
            "da0fd35163bc7eedac80ad1cbf06a4c3" ++
            "2a4a08523554256eb221395c76e1f79a5e3c5b9636673db3ba27eebf83154688" ++
            "88671f8441324e092124df31d396ad83" ++
            "67eb7c9d0afa44dae85d56208ba21ec7c1f0ed6a3678f5d97ba7089422c662d8" ++
            "6cd514fe853f38481632197c1ba07e4d" ++
            "92735eef3b75afc25ffa900769c74ba34f2d157e74bbab64cf413bc858cf6c39" ++
            "3e8afe24f9e71168e97db96717d0081d" ++
            "88a27257d8c692dd0e001f3fdc2090512550ad38725c10a201fc50f8dc89ecf3" ++
            "63b4d21a7d815eb78557d42e657cb44b" ++
            "fc785203e8de00f9e18af1c8e12953a33b0717af215d9b04b71fc320bdf4d558" ++
            "faf55d03d30844237551e35ed6606bc7" ++
            "06ca43a47e6c493e14719049065eb8e00760283ee72c1ae3ce019ce3263a90b8" ++
            "340d1a47b49b78d5cae9602539b37918" ++
            "6e5c1e847b69c75152036c8d9ef3c77ecd151bdae7ff36a459d0bbc1dfa33ce3" ++
            "dcd94ee2cf6ee08a77485746306ed987" ++
            "eebaae2baa544b543b5afe143e4122ade5adfa4fd463a246f29482dce7a51573" ++
            "aa18fce87f7edde842e7f21ff9e40c41" ++
            "01b922616ee4c14ea1af3c4d417fe8876af381027d837fc40dc684e81b9eecd4",
    },
    .{
        .tc_id = 8,
        .valid = false,
        .comment = "Missing NULL in the ASN encoding",
        .msg = "313233343030",
        .sig = "47dd8953f9fef033d428958a32a4b30983d7eb9950c3d9acd167d50d9445cafe" ++
            "2bd02f44db5f7c5f6f999d3e1cae5b74" ++
            "58cd3220034132a3195481fbe5ba6b878d85c6f8ec53769f28245dacf66b562b" ++
            "ec12399919265b3ce99c5f2217c3f5b3" ++
            "3228a7300a0e87174675b379ffcd8a048467f04df2b5b7a7b8e3b8ffeb2dcd40" ++
            "8a9363891518988a2a09453e98f7cd73" ++
            "aee8be03acb0bc8d67f7f944b62a717a7a5dc9869ac3d30e7fdf68cef439eabb" ++
            "8220c6923016f00b353ce5209ace5d38" ++
            "7a7f50dbe09a7d2e521f1ce57251c48883229dfcea220e31810aff68da937447" ++
            "15f0720d49d8a5f3df2ce56d8fa42c02" ++
            "300729e8099df6e8d39bcfed502a5ef910b024e09031e141266e5493e64202a7" ++
            "7c661da8c363f713b78247d8962b271e" ++
            "6ce968810775b6e76b577f01c24daeb7f765e9aa0118168103a51870dacbb414" ++
            "4389cb0e221e6529f9692005a2828e68" ++
            "936c339c96f7bcb4ae61494d03a3ff46adde34aec671b5aaff2fb61dc6011f53" ++
            "f9dd9a19bb6f0180ed90a4ed44ec0ecf" ++
            "97fc50c15607d1c6e42d35e36526f3a39278a7afa2601ba7610292bd6f04bff8" ++
            "5f8c4f32f32b42379085b461eaee65de" ++
            "85ef2fbdce1d0dc39120f5670ee2ba5b12902878d2eae39290909dc55d64d1d6" ++
            "b03cfb4b144dab9e7bd8cbfe8500576e" ++
            "1a9f300818abce002ffedb4e8f2f0f58eab36f5c81929b50578d4ca3626b87fe",
    },
    .{
        .tc_id = 9,
        .valid = false,
        .comment = "length of digestInfo uses long form encoding",
        .msg = "313233343030",
        .sig = "17ac14ac21d38aaa857542a9d871f7d81a829c39aa26cbe7db722f68e4397a7c" ++
            "758b11a0154edd42e1cc6b64047238ce" ++
            "4177558a0caac2a6c66136c8347ba058d6aadfa3630b4c44fa7205e0b8a9582e" ++
            "b5d904cdc7d25e5b9fc83bb4fc5723b3" ++
            "171834c07d59876f9ac771ee66ee17dae152dcfd86095fcd908697008ec17765" ++
            "36724d9e4322b6f7cfa59949a0b9be79" ++
            "90ada56722e6536b8e1442e0f0d8799ebb36e7881ccd52ddcd8a8033cfaf6d3e" ++
            "2a5f2d5aaa04291ab11e48e745c4de3f" ++
            "cad3120261d01eca03f502b69ea1d5d6f5556e9a198d663b05b7d631dc975cb7" ++
            "368b8f34fac47c621e60163914144b2e" ++
            "98e2f993606f1961d2f176a1b1eb17e119d48fd2249889a89be68ac78a415a87" ++
            "52f0425f1baa1cc5de9a4e0b51bed081" ++
            "ebdb538a70be96cf7519eeda55bccfa7ec5fc82acf88036af913cd8b30f18264" ++
            "6d9f7f02daa27306f0ea2fdf436a40ba" ++
            "ce578ec2166a4080c7cef4a862804820020d9bdccfb2289c99ae61ee3fb3b3a9" ++
            "d3f6df672c4690e8c943f2fe23b5718a" ++
            "199439c5b2dc65b63d37e00440fbba51660242550484c94c8b6f504b0bb4e257" ++
            "9f1f560042b721db7d2ec2ea175401c1" ++
            "4899062f9022fc0d8e4775c8d10c63cef61e9c649f771351b94620a3305f2d4b" ++
            "681c11089b5fddfbbdd291ccf9e1a997" ++
            "c1b2e6ab3cb1e1bdb428590ced534cd4da5a9548f3d8a6edc20139115d459853",
    },
    .{
        .tc_id = 21,
        .valid = false,
        .comment = "removing digestInfo",
        .msg = "313233343030",
        .sig = "bb673cbe9c34aa4e50653b50f151d67ed2c1297ecd20ae73a53df4fbb4987d51" ++
            "c3c229b0cc6063b220a0b3afcf5afaeb" ++
            "1881f1307da10a41af9588276b4649b0d023621ad0ee4df1fca2b4e7d1f605c5" ++
            "87c52b8bdc566097a72f99c29cb8d29d" ++
            "6167731441429ce6f8931a331b44d33b691d044a7efbe97a31cfa22129ad3df7" ++
            "633a78f3859ee5d4a970f404be87b5f4" ++
            "86e8006562d3312f3b13a934dcc48894dea5985505a917dc6976151f17a9818f" ++
            "6ca4ffcd2b020fe9cedf53945ba1b5b8" ++
            "40a7291f449f1b42c56da6d229e9d48b0e51764cdcd1e1709ef7a9e2def7306e" ++
            "32b6e8355140220b4a5c53f38aba8d50" ++
            "5fce60541a47eea7c7e3d8f2dfae74e1cd1725b4ed477a8771f55f51a50be57b" ++
            "b97f40329fde3a2acc3ec8d13f514283" ++
            "20a8d184240bb0af9ea0b67eb7d441ab63782f7e75e11aab72a7ac87e3fa6143" ++
            "c969b4ac80877bbb21e0b0c66be69db1" ++
            "eb46fe475cf6a1d5d46786cdd11ab88a99957f451cfc743a0928dfc5ba41764a" ++
            "b9154a8783edccad25f8336599ca5659" ++
            "758bb55f77d0b2ec2ef6f627047b7a15a82065dff9fb436fcfce4e747c2a0c52" ++
            "d30fdd3507835b49ef4158d77ad86cdc" ++
            "51293399aa7424369d2fc11bc93ca0c66d3d7a75f82cd2b0002b28c28cf3c91c" ++
            "a89b5115bfaca6d04a0daa82fc3d4dbe" ++
            "ec6e87db394b67026b6a595b5965db12cdd8ab2ca1519fc19d326056fec39ad5",
    },
};
const pkcs1_sha512_key =
    "3082020a0282020100c9a765c2661b4674cff3480e9a5e462ad0ad2fc9bc6fbe" ++
    "f62847b3113d20991f653967971c2825" ++
    "2753f5fbacce012c2a8ab592914d269efafa724fa4b920e340930c106f7b36f7" ++
    "9cebf0e62e88e0e476888e9f0e22186a" ++
    "cdb6c4523a232b65b4ff2cc22dc44f8a559527d79d7cd7dcf3773212f7bb9aa1" ++
    "33c31165cc663690bf123d73923c8389" ++
    "29ccafee59d6c7095b8d4a74baf2d192c9a4e87c4e12bc58013078b28a7789e8" ++
    "2e9f31de1f4d6a2aa6e80632be8e4bdf" ++
    "263e8d49b09416fb19c488c07ad8af722ab79182b23028a71e065d02412a9eeb" ++
    "c46d7d8f4e03d79238d8c0cb4a97a9a1" ++
    "200ebb6ec64042ebeccad9567526eeef12c17d94c1049c889970b96e94cc3531" ++
    "72a268a49c5e8bee13c15b39dec44f2c" ++
    "7a1aa37a7a0b6f72290acada32b1d8af1fc3dc8a89487ba81347cbeb1350925d" ++
    "30f923958106b49959c871e7c1dba55d" ++
    "a0772e362cf8621d78610868b894e16e5dfec96874a93a4cf379b47e7e318ce3" ++
    "15066d70ee3938140a60148f205085ce" ++
    "f8a7700ca3c53d52a5756a63b3b16f153062b61262a68496210c8be4ef3f9029" ++
    "ca0ea0e3b3a0d5d6d226edbbf44daf8f" ++
    "045dc286ded3c4ec4db6b45347079f33eaf98e3c95b4b60e79ef4a3093feec54" ++
    "3703422ba74a118511c2193b54fe8b63" ++
    "3866ed2c705ccbc6e7d9d3656809ec3d3356e7400a9648ec37505041e3e31af1c02eefe924a67047d30203010001";

test "Wycheproof pkcs1_sha512 representative vectors" {
    try runVectors(
        std.crypto.hash.sha2.Sha512,
        .pkcs1,
        "rsa_signature_4096_sha512_test.json",
        pkcs1_sha512_key,
        &pkcs1_sha512_cases,
    );
}

// Source: tests/fixtures/wycheproof/rsa_pss_2048_sha256_mgf1_32_test.json in baskingspot/tls.
const pss_sha256_cases = [_]Case{
    .{
        .tc_id = 1,
        .valid = true,
        .comment = "valid signature",
        .msg = "",
        .sig = "4f01e0c12b08625ecac89a69231906edf826380f37c959a96690d046316d68ff" ++
            "ce9d5c471694fcebfc6b455348646892" ++
            "56e4fc81c78e583f675d0c94b449647451e81beff01a11a516d5e5ce3f1a9104" ++
            "37cb8a3a5096b19fb15f4524a35b23d8" ++
            "9cdba12cf5b71aac1047b28c562df7c5542c34ce23a182cf7e0e231934b17294" ++
            "799d44877a1d68ef1b8f073619b7618e" ++
            "6b7c22db20030d98cf591ffc3d4da5f58613ecd5ecfc3b40a1d02f40891ca436" ++
            "95cd4c088b05a8054c89c595a47e2748" ++
            "16f35384226f74459ee63e25a1bfc03c360490552ec38343f8ace502f065303b" ++
            "00bc0ec320711b211fde92e57feb9013" ++
            "c3609342495ec0d7cabdec21e54acc38",
    },
    .{
        .tc_id = 67,
        .valid = false,
        .comment = "s_len changed to 0",
        .msg = "313233343030",
        .sig = "5e91b5dcbf02d6f19621d41a83dc8f15ea83c0edb83765ef029b0acac2e1ec89" ++
            "18b1d2afe1fadf11c48d27594cb9c01f" ++
            "ed79d90e5d5a8085c438450111aa7d9fa39c2345b14fc3c2cb34128f86db5eb0" ++
            "0bdf8dfe38d61f29a41fe31342e7aaef" ++
            "cb4b122eb5d63c2f5c263c8df8450e9428ffef974d535818d51dc03a7d60c8b2" ++
            "d16c999ae46d73ab40515fe601d9b89b" ++
            "1d09c6d60cd51639a97c1d211e097609ba5e8c319c6fbd21b34a634ec8fb8971" ++
            "c5aae21c70b847a4539cc10dc314ddd8" ++
            "a9629e8a0e51c66c0cb61fd1f7228c01c6769190abe9bac9a389780005001435" ++
            "8594e0fb20dbb458b12aa1346826cc9f" ++
            "7e9c5352b073d62853dafe77c848cb1f",
    },
    .{
        .tc_id = 86,
        .valid = false,
        .comment = "first byte of ps modified",
        .msg = "313233343030",
        .sig = "31ce7ca597f76ab95d47563f728ff93bf43d9864e5bd1229b824ae26b5a13c79" ++
            "f6f7957217b37e1af0537fea81616187" ++
            "ff08a0d5c98a92da8dba61bc5c14da3321fd1146d83c2cbd0ec0687d81f6d734" ++
            "9f5a0cab0840e22cbfa83f02a79d321f" ++
            "f88830d47d4842c0b032c27a181ac06a42cd0bfedaf75f2daa53f64eacb59865" ++
            "45bcf150b8d433e66b698f2553f9da25" ++
            "9bec319d8c0cec05d9c320e7300463d41eb077028c1e0a7d6d87d4dddf54c5b7" ++
            "8d6a15e4527e37110b9b9ad2f3b2dd0d" ++
            "b591227d41cc9f26f2349581dd89e0ba639d0cf9f8c86fe819dbadc688522b58" ++
            "d7284caabf843e7143395255e9a0d710" ++
            "ffbef6ad13f6a9361e20d2f6f5a414f5",
    },
    .{
        .tc_id = 102,
        .valid = false,
        .comment = "signature is n",
        .msg = "313233343030",
        .sig = "a2b451a07d0aa5f96e455671513550514a8a5b462ebef717094fa1fee82224e6" ++
            "37f9746d3f7cafd31878d80325b6ef5a" ++
            "1700f65903b469429e89d6eac8845097b5ab393189db92512ed8a7711a1253fa" ++
            "cd20f79c15e8247f3d3e42e46e48c98e" ++
            "254a2fe9765313a03eff8f17e1a029397a1fa26a8dce26f490ed81299615d981" ++
            "4c22da610428e09c7d9658594266f5c0" ++
            "21d0fceca08d945a12be82de4d1ece6b4c03145b5d3495d4ed5411eb878daf05" ++
            "fd7afc3e09ada0f1126422f590975a19" ++
            "69816f48698bcbba1b4d9cae79d460d8f9f85e7975005d9bc22c4e5ac0f7c1a4" ++
            "5d12569a62807d3b9a02e5a530e77306" ++
            "6f453d1f5b4c2e9cf7820283f742b9d5",
    },
};
const pss_sha256_key =
    "3082010a0282010100a2b451a07d0aa5f96e455671513550514a8a5b462ebef7" ++
    "17094fa1fee82224e637f9746d3f7caf" ++
    "d31878d80325b6ef5a1700f65903b469429e89d6eac8845097b5ab393189db92" ++
    "512ed8a7711a1253facd20f79c15e824" ++
    "7f3d3e42e46e48c98e254a2fe9765313a03eff8f17e1a029397a1fa26a8dce26" ++
    "f490ed81299615d9814c22da610428e0" ++
    "9c7d9658594266f5c021d0fceca08d945a12be82de4d1ece6b4c03145b5d3495" ++
    "d4ed5411eb878daf05fd7afc3e09ada0" ++
    "f1126422f590975a1969816f48698bcbba1b4d9cae79d460d8f9f85e7975005d" ++
    "9bc22c4e5ac0f7c1a45d12569a62807d" ++
    "3b9a02e5a530e773066f453d1f5b4c2e9cf7820283f742b9d50203010001";

test "Wycheproof pss_sha256 representative vectors" {
    try runVectors(
        std.crypto.hash.sha2.Sha256,
        .pss,
        "rsa_pss_2048_sha256_mgf1_32_test.json",
        pss_sha256_key,
        &pss_sha256_cases,
    );
}

test "Wycheproof RSA-PSS rejects a same-size wrong key" {
    const key_der = fixtures.hex(pss_sha384_key);
    const signature = fixtures.hex(pss_sha256_cases[0].sig);
    const key: rsa.PublicKey = try .fromDer(&key_der);
    try testing.expectError(
        error.SignatureVerificationFailed,
        key.verifyPss(std.crypto.hash.sha2.Sha256, "", &signature),
    );
}

// Source: tests/fixtures/wycheproof/rsa_pss_2048_sha384_mgf1_48_test.json in baskingspot/tls.
const pss_sha384_cases = [_]Case{
    .{
        .tc_id = 1,
        .valid = true,
        .comment = "valid signature",
        .msg = "",
        .sig = "0e899239050ab21c102394e6d22090f51a225112a73257413b7fbc9dc5c479aa" ++
            "21537cbe2b126b69b7857d97c58b5425" ++
            "cbd67b41e8b17c37d6df0bb0d73bd468103ac09a11ee5edaa42dad5080765b53" ++
            "9921c031994cd02b367b586477ddf45a" ++
            "280499cc31d5f2853874836c0ed0c220cd388e698d94f10d20f696030af751ba" ++
            "9ebe44a19341a9f539ceebee0c0da6ec" ++
            "6333da9c7bfd44b6e48ef29bc07c43e9f0d829a888b6b19dd282dbe29e93d80c" ++
            "46a6fd0416c912967319b5c967c85002" ++
            "654f75ea03f5ad1e3c7e5c696c01d0bbfbfbe22d3a5ead904c8d810b655443da" ++
            "34d76e2f71ff58401bc0d93adcd38175" ++
            "c94a2ae6a2b4b8066b53a9fc38fa5740",
    },
    .{
        .tc_id = 99,
        .valid = false,
        .comment = "s_len changed to 0",
        .msg = "313233343030",
        .sig = "69a1af712699465ff84ed85dbb35323df339f7627310b2b3cf2b8b9fd4fa5cb0" ++
            "f536680d7bf905347a642c1960c3e174" ++
            "95770bf939b7b3d426ed2209b5e47a6029af076a8e95f9a7fc959041d2e221d4" ++
            "33f3836e37b6075a8388a2a6aed17855" ++
            "28cc79348d4dead276988f7f49d827c0ebbbfe7aae9d946f16c7a3598da58771" ++
            "0a8d9fc72ca537534959c76a35c91ea9" ++
            "0989dd0fce6bbb0d0f8c439188e51e0c82debfab4ac1dd7df3c3e48627039a9d" ++
            "3829a7f08432da36b6ca6d9ba0f9a15f" ++
            "6a61afa09c1ad305c3182e0a88e128192d8d064af7037950574cfd21b1ddb5f5" ++
            "62ceecefed4e62c6d12f82135aab2c0a" ++
            "6dba9a181945f56943b4a81faa42fff0",
    },
    .{
        .tc_id = 119,
        .valid = false,
        .comment = "first byte of ps modified",
        .msg = "313233343030",
        .sig = "980b9b0f09e2462fc6153905c07b6ce955b1748c4cac4dee4eac36b525d429aa" ++
            "dbf2ba9cc29fe7797b8c8303d72f999c" ++
            "2e2c5847c25325699064ad5d769a6b0ceaaeff84691ad2e6a6d9b7305bbefc89" ++
            "29afbd4b8121bd7dcb290ef9aac59bcb" ++
            "bd45d6a3b33776131f26737e2f5b7d7ac7cce4f82646f40fb139d53a7740a3ef" ++
            "7584c1120fb8171eb644d33051260012" ++
            "e060d3404a1158d1716b6f2b85a5a837df705f9646d99fd71d519925776c5c09" ++
            "842cf40b135e83ea5a116c830537a438" ++
            "043d31b8939ea45a1b50540aa68d6be146d5f69fd07915f2af4ee212d849feaf" ++
            "33136cc703c00832bb195ff97a6ce478" ++
            "3993a56c681a62c290254d4ae9626591",
    },
    .{
        .tc_id = 134,
        .valid = false,
        .comment = "signature is n",
        .msg = "313233343030",
        .sig = "cda6fa5ca76bfe0492ec57e0a3bfff7272dc8d1e25ad1fb338aa050f02c104e6" ++
            "3133d6b5b7c4985ebbae9ac036a5b9c0" ++
            "3074d60aec8e25baf392a0c430ff05b88e948805d3dd74511d8885250a7b5742" ++
            "15ada015c559076686e253ccc96c0815" ++
            "b1291ee787cc3363b4f77d930eb998d7c582b24cea9ce21de9722791989863a2" ++
            "7ebc80a00de5bd2f9228775e5a4ceb05" ++
            "4d58c9be36a054336971a13642dd9510dd696aa268db3aab2299d5d88f8e5624" ++
            "34d1427094d3df8e72d1ef69b4ed34d1" ++
            "2bac375223b2a25cf227f735f816e85e17239304769a6082154cd15899fc1eae" ++
            "fb69b748a3e5ed24d38372597de3e4e2" ++
            "a27b951d6ac7db182d6809d8ff511b7f",
    },
};
const pss_sha384_key =
    "3082010a0282010100cda6fa5ca76bfe0492ec57e0a3bfff7272dc8d1e25ad1f" ++
    "b338aa050f02c104e63133d6b5b7c498" ++
    "5ebbae9ac036a5b9c03074d60aec8e25baf392a0c430ff05b88e948805d3dd74" ++
    "511d8885250a7b574215ada015c55907" ++
    "6686e253ccc96c0815b1291ee787cc3363b4f77d930eb998d7c582b24cea9ce2" ++
    "1de9722791989863a27ebc80a00de5bd" ++
    "2f9228775e5a4ceb054d58c9be36a054336971a13642dd9510dd696aa268db3a" ++
    "ab2299d5d88f8e562434d1427094d3df" ++
    "8e72d1ef69b4ed34d12bac375223b2a25cf227f735f816e85e17239304769a60" ++
    "82154cd15899fc1eaefb69b748a3e5ed" ++
    "24d38372597de3e4e2a27b951d6ac7db182d6809d8ff511b7f0203010001";

test "Wycheproof pss_sha384 representative vectors" {
    try runVectors(
        std.crypto.hash.sha2.Sha384,
        .pss,
        "rsa_pss_2048_sha384_mgf1_48_test.json",
        pss_sha384_key,
        &pss_sha384_cases,
    );
}

// Source: tests/fixtures/wycheproof/rsa_pss_4096_sha512_mgf1_64_test.json in baskingspot/tls.
const pss_sha512_cases = [_]Case{
    .{
        .tc_id = 1,
        .valid = true,
        .comment = "valid signature",
        .msg = "",
        .sig = "bbb7dab2ab26bb86660f02822cac2ce6317872ed07b83022e693c9ad38ca7464" ++
            "37cb3601e26a39ed4ee528e023a9f418" ++
            "d16c88bf0096e5e83aae2365ea8aae415f7012f5a303ad2bc37f9749d307ef9a" ++
            "1e4b6a48e49770f46dec1b3a29c96d14" ++
            "bad91a441413012cc4a032f8b31d110fc1df22d0ad173be06ab6b81f557d8511" ++
            "5b62cc5c557744048771d10ba187f39b" ++
            "28b6166c7560145192ad1e9f3b61a6bf9bbfc61ea567ed5c95a807716644ecce" ++
            "8f33de35cccc7813a57605d5754db66a" ++
            "38c744ca7a468bba3a0dac4046e472bcd98757383c5fe1c227763b3b1597f17e" ++
            "69f11599c16e7175d70cca60b719c008" ++
            "e0629288679644015352c169cac298259cf5724671e316f4c914b522bb507d7f" ++
            "5afb3e9599901aa77ce431102a925cf3" ++
            "a66bd1708a8ed1f3428aa9aafe41fc433ea3ea0e5326efa65b42ffe1bc3b7eaf" ++
            "d1c52302ecf7d3aa326067b6ed892af9" ++
            "ccb0ca0ca8dc1fa111bae768fed2213de448f8aef2497de83a2d046b7d9a4c1c" ++
            "487bf3892022a243dff3e3c3ba713032" ++
            "c5f6bc63d1f206d1831aaab55129787ffcb18b164edecc6fbfb90284b3dfa6a2" ++
            "8557b72864b1b8a63d8ad406339badab" ++
            "7b724dec46e4cfaac2b545537aeb3ec2b72d6266172eabd22dc276a626663940" ++
            "201bb08a6c91d59fcee8205667a54cb7" ++
            "be5770cf6eb5fdbf4a6b76fcc5a7b34b6a56f1bf89ea8ff25ec364dbdfd5159e",
    },
    .{
        .tc_id = 136,
        .valid = false,
        .comment = "s_len changed to 0",
        .msg = "313233343030",
        .sig = "9e591980e9ec3d62e2edc3163ac8206fc09fe026a2f7e622dc5a6d02976d30ec" ++
            "f141295335008d91a223ee98a1435414" ++
            "94ccf7cb06a1aa61de524fb5bb4b379a67ed2ced447c7b395c57a625f835dec6" ++
            "844c3b67a85aaae10e273d3902f5f305" ++
            "39711f98d73f86beccd798b98541a84a03ccb3379e8eff88c19c88aac7b7ea99" ++
            "758194ffa6660153d4f22c1252dd1b7b" ++
            "574e19b3492f28cc097d3ee3f30f6b88576bc6299512f9f8749e0b297295bc27" ++
            "5ca59f8056decfca9f3980e6f8d6e07b" ++
            "73e1a8ae8b3847556cd67ab77b96618979ed37744be2d6bc9f2b671615f1d4c4" ++
            "c1b419f05036148182ad4c6375f9e3c7" ++
            "cb37bb75d16c4486e97c0ac5685995cd8e5d76452934b26105be9074b2f8daeb" ++
            "1add13c9b127dca2858e5c80e686791a" ++
            "6f98cd98e540bdf27d21b2dc9fc84e09561df968d73c190b3081293d666be7d9" ++
            "91761f4722450ac249a6eb4bcdf190c2" ++
            "14630c85243a6c5970184e257c00c5a2a18bcd20195fd041887f001e06d4a604" ++
            "9e210cce62356f99853f3da2522d3d63" ++
            "739fbb2ff315e68ab4a05ba1e29e5b93808df51aeaced52539d7b956db2f2299" ++
            "99ac09a6d4c2ef8714ef9d4783f53855" ++
            "9f29af9d850bf71b001f231270874fb8dc60f1d1554f60fa69cd657112530e22" ++
            "563fcde26c3c86137e476a2fc1d8ba4a" ++
            "15dda42d4d8a20fbbad7586f472b716d6ea2ee30f1c111bdbb3db8e5e2d933a8",
    },
    .{
        .tc_id = 156,
        .valid = false,
        .comment = "first byte of ps modified",
        .msg = "313233343030",
        .sig = "3f0630145643c3237eb00d056111122625a32c38da618621e55a1e18dad8d55b" ++
            "e7f0f44350de88b24e4bd474987a0592" ++
            "798ca0d99cb74f98c44f9b2ae505f5d641a0183cb0871e70627f4df10bc32d74" ++
            "64b60709dde638272c5df0abc9c1a9cf" ++
            "b2f509810593e2c185bcee6b7f43beec39af2eed285d135734e7108213dbf739" ++
            "ab0bb5a3558d60c6862f5db428fcad2d" ++
            "d9b5ce833c59bd5137b05e007b90f3e80fb767a441b18d611ee112a2c3fe57e8" ++
            "3372137abdbe1c12e1b17885486c5a45" ++
            "6225ac73bc29e07c50c482e7f0cea645661169349ecd3bd7d48ec6c6ae1eb685" ++
            "2829ae07978fe18b06fec691db17b19a" ++
            "2e535de184c8f04bf919b4d8bcbbe0496fb9d06bbbc0cd130e61bfc603e6c533" ++
            "62f1a7625730829d804bf67dd0aced66" ++
            "9cb50bb0bcb891b08e20380edc7ca95d4881145606ba71acb59f480abb858d79" ++
            "b3ada922dfcbf84d0bed36c245d3c026" ++
            "31c5cb7f3ded31dd89b22b3b5fc362b16e2acfc82a10a103753258b25b1e19be" ++
            "0c16a44fed0178c977c625114a6f4d0e" ++
            "280b68ab7467688f40bd5b17898a624089985d364657905e1e7f60441b8ea777" ++
            "df69e539dc4cae3d437b83e426b374fb" ++
            "fc3ebff29c347826e57bc9d701a231f1e04c55c04f42328aefacca38a7c597a3" ++
            "61dd455469cb219ea5e0cfe3854b006f" ++
            "b592efb5b40947c4cacf6013eb9bcd2850fd3323c51128bd843f8cec5151be8d",
    },
    .{
        .tc_id = 172,
        .valid = false,
        .comment = "signature is n",
        .msg = "313233343030",
        .sig = "c9a765c2661b4674cff3480e9a5e462ad0ad2fc9bc6fbef62847b3113d20991f" ++
            "653967971c28252753f5fbacce012c2a" ++
            "8ab592914d269efafa724fa4b920e340930c106f7b36f79cebf0e62e88e0e476" ++
            "888e9f0e22186acdb6c4523a232b65b4" ++
            "ff2cc22dc44f8a559527d79d7cd7dcf3773212f7bb9aa133c31165cc663690bf" ++
            "123d73923c838929ccafee59d6c7095b" ++
            "8d4a74baf2d192c9a4e87c4e12bc58013078b28a7789e82e9f31de1f4d6a2aa6" ++
            "e80632be8e4bdf263e8d49b09416fb19" ++
            "c488c07ad8af722ab79182b23028a71e065d02412a9eebc46d7d8f4e03d79238" ++
            "d8c0cb4a97a9a1200ebb6ec64042ebec" ++
            "cad9567526eeef12c17d94c1049c889970b96e94cc353172a268a49c5e8bee13" ++
            "c15b39dec44f2c7a1aa37a7a0b6f7229" ++
            "0acada32b1d8af1fc3dc8a89487ba81347cbeb1350925d30f923958106b49959" ++
            "c871e7c1dba55da0772e362cf8621d78" ++
            "610868b894e16e5dfec96874a93a4cf379b47e7e318ce315066d70ee3938140a" ++
            "60148f205085cef8a7700ca3c53d52a5" ++
            "756a63b3b16f153062b61262a68496210c8be4ef3f9029ca0ea0e3b3a0d5d6d2" ++
            "26edbbf44daf8f045dc286ded3c4ec4d" ++
            "b6b45347079f33eaf98e3c95b4b60e79ef4a3093feec543703422ba74a118511" ++
            "c2193b54fe8b633866ed2c705ccbc6e7" ++
            "d9d3656809ec3d3356e7400a9648ec37505041e3e31af1c02eefe924a67047d3",
    },
};
const pss_sha512_key =
    "3082020a0282020100c9a765c2661b4674cff3480e9a5e462ad0ad2fc9bc6fbe" ++
    "f62847b3113d20991f653967971c2825" ++
    "2753f5fbacce012c2a8ab592914d269efafa724fa4b920e340930c106f7b36f7" ++
    "9cebf0e62e88e0e476888e9f0e22186a" ++
    "cdb6c4523a232b65b4ff2cc22dc44f8a559527d79d7cd7dcf3773212f7bb9aa1" ++
    "33c31165cc663690bf123d73923c8389" ++
    "29ccafee59d6c7095b8d4a74baf2d192c9a4e87c4e12bc58013078b28a7789e8" ++
    "2e9f31de1f4d6a2aa6e80632be8e4bdf" ++
    "263e8d49b09416fb19c488c07ad8af722ab79182b23028a71e065d02412a9eeb" ++
    "c46d7d8f4e03d79238d8c0cb4a97a9a1" ++
    "200ebb6ec64042ebeccad9567526eeef12c17d94c1049c889970b96e94cc3531" ++
    "72a268a49c5e8bee13c15b39dec44f2c" ++
    "7a1aa37a7a0b6f72290acada32b1d8af1fc3dc8a89487ba81347cbeb1350925d" ++
    "30f923958106b49959c871e7c1dba55d" ++
    "a0772e362cf8621d78610868b894e16e5dfec96874a93a4cf379b47e7e318ce3" ++
    "15066d70ee3938140a60148f205085ce" ++
    "f8a7700ca3c53d52a5756a63b3b16f153062b61262a68496210c8be4ef3f9029" ++
    "ca0ea0e3b3a0d5d6d226edbbf44daf8f" ++
    "045dc286ded3c4ec4db6b45347079f33eaf98e3c95b4b60e79ef4a3093feec54" ++
    "3703422ba74a118511c2193b54fe8b63" ++
    "3866ed2c705ccbc6e7d9d3656809ec3d3356e7400a9648ec37505041e3e31af1c02eefe924a67047d30203010001";

test "Wycheproof pss_sha512 representative vectors" {
    try runVectors(
        std.crypto.hash.sha2.Sha512,
        .pss,
        "rsa_pss_4096_sha512_mgf1_64_test.json",
        pss_sha512_key,
        &pss_sha512_cases,
    );
}
