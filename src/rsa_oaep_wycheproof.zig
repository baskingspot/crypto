//! Wycheproof RSAES-OAEP-SHA-256 decryption vectors (#65).
//!
//! Source: C2SP/wycheproof `testvectors_v1/rsa_oaep_2048_sha256_mgf1sha256_test.json`
//! (2048-bit key, SHA-256, MGF1-SHA-256). Every test case is included: valid
//! cases with and without labels, invalid padding, and invalid ciphertexts.
//! Invalid cases must all return the same `DecryptionFailed` error.

const std = @import("std");
const testing = std.testing;

const fixtures = @import("fixtures");

const native = @import("backend/native.zig");
const native_key_loader = @import("backend/native_key_loader.zig");
const rsa = @import("rsa.zig");

const modulus =
    "a2b451a07d0aa5f96e455671513550514a8a5b462ebef717094fa1fee82224e6" ++
    "37f9746d3f7cafd31878d80325b6ef5a1700f65903b469429e89d6eac8845097" ++
    "b5ab393189db92512ed8a7711a1253facd20f79c15e8247f3d3e42e46e48c98e" ++
    "254a2fe9765313a03eff8f17e1a029397a1fa26a8dce26f490ed81299615d981" ++
    "4c22da610428e09c7d9658594266f5c021d0fceca08d945a12be82de4d1ece6b" ++
    "4c03145b5d3495d4ed5411eb878daf05fd7afc3e09ada0f1126422f590975a19" ++
    "69816f48698bcbba1b4d9cae79d460d8f9f85e7975005d9bc22c4e5ac0f7c1a4" ++
    "5d12569a62807d3b9a02e5a530e773066f453d1f5b4c2e9cf7820283f742b9d5";

const private_exponent =
    "24cdc62317f5d72a6f6ba6cc9632899b01d1ff28867d72f61688995bc855a4e4" ++
    "20a8405250089bdb13cf8e09543827b748b9d27fbb2b4d9e20af8c5a6a862796" ++
    "d1a4cc18ad16ea678bc1bd4a83bbbe9c5e57453b5ce7388e41a3ba4ce2b77b44" ++
    "38a229e954f720dae0353dc088ac8a76b26dc276f8e1b7851ddd6398ad16ff2e" ++
    "78195123b9b036e945c38c9d12434f6df76fe22359eb3e1ac9c011678fc926fa" ++
    "d3ae475a4fffff55feb2d147e9c894f4c0e29a599e762462482d968bf4278094" ++
    "5fc0d2c31c573c4431b8f4fe8b8c67bec815abd44f7a86edca1c2308737358d2" ++
    "c2ae5e2e0e2dadf730980262377e58b13b7d9992060a0bc870ccfdb4a9319ee1";

const prime1 =
    "dc431050f782e894fb5248247d98cb7d58b8d1e24f3b55d041c56e4de086b0d5" ++
    "bb028bda42eeb5d234d5681e5809d415e6a289ad4cfbf78f978f6c35814f50ee" ++
    "bff1c5b80a69f788e81e6bab5ddaa78369d659d143ec6f17e79813a575cfad9c" ++
    "569156b90113e2e9110ad9e7b48a1c9348a6e653321191290ea36cfb3a5b18f1";

const prime2 =
    "bd1a81e7977f9898122273ae3222b598ea5fb19eb4eabc38308a5e32196603b2" ++
    "e500ffb79f5b886816611debc472fac45544070beb057c941378a6868af3b7a0" ++
    "3d3f9880ec47d5e089b94fbde542aba9ae8d72c57088d7abf5b131f39098f7bc" ++
    "160f90536abc9492fd4e06f3ed7299d4b97bb03677207d95669f140cfbc20f25";

const exponent = "010001";

const Case = struct {
    tc_id: u32,
    valid: bool,
    msg: []const u8,
    label: []const u8,
    ct: []const u8,
};

const cases = [_]Case{
    .{
        .tc_id = 1,
        .valid = true,
        .msg = "",
        .label = "",
        .ct = "6e62bf24d95aff6868afec2a92a445b6458f16f688c19fe1212f66a631378316" ++
            "53cedd359d8cff4dd485d77dfd55812c181373201f54aafd65730d2a304e6234" ++
            "55d51125d891e65d97fce52341cae45fb64c38a384a1c621e2713ee6794633f0" ++
            "29a9fd4d774f56551eac2176162e162640f25eab873a3451c475570f19228bce" ++
            "de4c67c370a75ed7fabccd538c9819eff182481b10d42f1a9f6a05373b8cf9b7" ++
            "1818d467bd3b8ebacb619e8ad42916e600c043effceb3855bc48a629e60ae886" ++
            "f51b2a7876b0e623fb2ce68af4b039242f963adb0e4240aed0ed07f65f1ee7c0" ++
            "cc77d210d0c2d1dc10c81b881aa0c9c9e9499665cf2970d2ccfeeb3191531765",
    },
    .{
        .tc_id = 2,
        .valid = true,
        .msg = "0000000000000000000000000000000000000000",
        .label = "",
        .ct = "207180c340658b5154ae45d2e4e7326a0997c683a26b595e536a29333c4b6614" ++
            "9af85e029d5419a39e3a147b221516ffd86b6b4b66c3e0c4c49fe8c57a2f5c37" ++
            "b8704b9b592b80db9cd788a4ed51ab4f0a1cbed63bd18d1f06a22f225866b0c2" ++
            "c417cb23473b7ba4250b1353bd2e5b4f0f937cd2efe5fa38db3c295f7748b970" ++
            "088657db4aa9a76e1ee6fbff166ec1861d00d085326c7384bdd1bc2f400d4f74" ++
            "dbdfadaf3fdc46073e668573e02030b9eb5af58eb540c66677a771194479ec00" ++
            "98d858a2ea45d0ba1e6b32440dfbac745000554d51a17684ca964b02a74d479f" ++
            "1d432ef763ef4059715a4348cfe36a215359712f25b6977903be4adb92febbf6",
    },
    .{
        .tc_id = 3,
        .valid = true,
        .msg = "54657374",
        .label = "",
        .ct = "5eab3f0741e63986ed647d53e1cd71df041986900803d0f99c68355d249a15a4" ++
            "7dc5b4f70a191477654299e5a2731f3b4eec76dea18262fc696ac794e5f66cbf" ++
            "cddac4472c578e246c26707598055584540b839836b1404c5611ae558a984cee" ++
            "8fd036cea924e0be2474a940f61e0acc14fcae95ebdc59942a9ce9af9a9c8199" ++
            "9f7f6815f057ffdc2533cb15d6391d1e2d95f16f9c04209c889a4c359c7d2926" ++
            "d28a66e2b030a416b928d2825627998e5191fb4983a6e65024262d94fc09187a" ++
            "2d78162122433251d1bfcc8e507d06eba2d229c10031261da32ab8ccd15f1c5f" ++
            "9fbf07ed158483d736a110af4b44d6a4da60d6cb519b4454213cf9f0dc560f2b",
    },
    .{
        .tc_id = 4,
        .valid = true,
        .msg = "313233343030",
        .label = "",
        .ct = "0da290b0bf71a1141b2adc62b5b42b07fc52520cb05d1f39ccca7b7c22d379a6" ++
            "c2f2d93143d057050140527a1e5638243938b531ec3de7014b0151301e49b9fa" ++
            "433482a02abdfd94193dc9c70157e557776a69ded01ecbeac405133595c61165" ++
            "a428b6284729a4746b47d2bbaca9d7432c3b5693591cfee488eb3c68ddb6cde0" ++
            "dd61cfc6952423f994abecee34f5683732b29934a2c498ad48cdd30c14917718" ++
            "9f48eefd9cc7232df18be11ff5f7e3af7319e3115997c599e2d8f7f4f663dcc4" ++
            "0032d403436d3058a5ea66473660f0e195281ec6eba997d2a951ca6ca5f3c112" ++
            "715c89da1d3dfb20a21940594ed10ade90ed7452b753757d7241cb8a803c373a",
    },
    .{
        .tc_id = 5,
        .valid = true,
        .msg = "4d657373616765",
        .label = "",
        .ct = "121196e51a3f4476bfb6adddfdeb3a25dad72d1ea315d652f331a43631ad3672" ++
            "4b3d14532110dc44e407b1184618f115677b33751fb0e8786ba220cfa7fc3fce" ++
            "22822eabdd4fc2761c7f34a04e8f13c1021c31adc123a32d871f0da6cdacab9c" ++
            "020222da52afd5c307a6e55e4566944403fda426ee2c6c973ccaaafe2d081ed8" ++
            "c5b1dc00662424e395faed86c9ae19a3a95950c83d2a9ad5c7e7f670faeb123a" ++
            "cef07fe7795ad298aafe543504d7811336b3e2ecb1622bc90599a185b34700f8" ++
            "f4c52a651d73ea57e8cfa80e61d9da61f36951c7194ae4dee3c6e67b5757a396" ++
            "85dd3fe01cb87620a54666ff8132e93d7081d38ddc9f079431075e96cca78f59",
    },
    .{
        .tc_id = 6,
        .valid = true,
        .msg = "61",
        .label = "",
        .ct = "7ae8e4f5494393be144d81517f11baf4b634bb68b2f0ea9b30731035e8cbf428" ++
            "3c0ca99120f60b75ef685e989fecd7a5dc524cb66292a0ab87ebc61e67baca1a" ++
            "8aed99350edee045dfdd029406acb707d85dec9555169cf7ec5118d8f29d182f" ++
            "205e2859a8dcc5122bed640ad0ef128deb21785efaa20f92067dc216cf40c15b" ++
            "d7130e2c094131917950a816da814c5990fa6beed709a0218f4ddca2473796e1" ++
            "b44cff6d7ed601c574a784d0865d3afe5fec023ebe71bca881da5637e3d1d172" ++
            "38c20a5bd0075bac018f07898f74b9e6dc0fa3d5f8d0b274dfef3e6720d8396b" ++
            "34a81ac2e64da5b3e5d7666323ed7c56e8bdd179f3c6b2cf05bcac402513dd87",
    },
    .{
        .tc_id = 7,
        .valid = true,
        .msg = "e0e1e2e3e4e5e6e7e8e9eaebecedeeeff0f1f2f3f4f5f6f7f8f9fafbfcfdfeff",
        .label = "",
        .ct = "096958786ee7972050d67a9e4b69d6c6af7db7cc674386df725770dd29129b82" ++
            "6e39552330104c8d71e6cc3a3014dd2f61b54153af51b0438d447ee939f9e3c1" ++
            "3bb8b00a37dea6a068f6c9d27e848b1be7a1eeeb3ee50b78036fba95ae46948c" ++
            "a5b13f356ea24db10f60dc09e4b8bad8f766b668ef72524432080a0ce00ed676" ++
            "d6d5e354984b1078520412525848156d06f0652469f95791baa3d9a798ae5370" ++
            "94f76f976faecd5c9ce0c930a75910c63dacf63485cb4b5e7bdbcf4d80e74037" ++
            "eaa1a8fe4b52930bec6be99cf6ac88cf5878dbf6859d456a95dbc34654eec425" ++
            "de84ca2a535d517403a9aada827e7d0093ecfc97ed056a7652825e9a45cb2dcb",
    },
    .{
        .tc_id = 8,
        .valid = true,
        .msg = "313233343030",
        .label = "0000000000000000",
        .ct = "6583e2f176aa7e7f655d2c53497349c156c8851fb23325589e85fb83bfa85734" ++
            "6caba222cdaa3234e71564154298c24dbb85e18822a1d5e7faa47863a64d7687" ++
            "4a3cbc70f4d9f137426a344c473fac1dd7008a9973765e9f66c5b492535a647c" ++
            "273c4f78ceb5aa7ba963a2142f2ce4a81f804c002b9b2eabb3c75e80a3c6ceaf" ++
            "e5384a544c672a5d28d32bb87115f43eb79775fd9b3f4a2f6e6a89368bdd95ef" ++
            "1d014877b60afdb1234acd57653a65459f01b2fbe381f22a739504b4897a7e6c" ++
            "33b6349b276db6083abad9c169405859b800c812237634b503de6ada43013c1d" ++
            "86697a135be78a9784576d796d62aa7819e2ea0e2d902ffdd9cfdd1ae66212ee",
    },
    .{
        .tc_id = 9,
        .valid = true,
        .msg = "313233343030",
        .label = "000102030405060708090a0b0c0d0e0f10111213",
        .ct = "a0443ba434156d0b503ec662f5eb5b10e20ad0cb8233720ee187ba986e4811dd" ++
            "312844d3edb26bfaf51b4b9268dc3c76072dd47c199d713c91824da23ff00481" ++
            "ee69e9d4cc543120fc33b7244bf0c1ad5fdd1ae9cbada7fe9a70ad0afaaaad83" ++
            "61e8dc4b3198ae661a84e275b60bf2ebb85e512da785d2fc3482294fa1196768" ++
            "1d7bceffc08ce0e36f0a8af7fcfb1337186863c2c1c1b94c9ec9785cd3d94d15" ++
            "437c23b775677f3d29a4c9e52f13398fd14661160e5868bca97625aa6c7ecb07" ++
            "bbb479644def353f1f01a4c4100f9adb82c4f6a265a5ee962da58c3c042aa549" ++
            "c9d2de3008e7448e0c4b9b4ac8f5e4d8629873909bb995ccc0825fe87d81d596",
    },
    .{
        .tc_id = 10,
        .valid = true,
        .msg = "313233343030",
        .label = "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
        .ct = "26aa8e7931ed624bfd4077e3b83ec08de080483a61641e877f493fb7d0ae4dfe" ++
            "bd4f05612a2e4869d20d440a64e928b13daa3b79da2ed674b99421df7e7f625a" ++
            "22b1c71136da27db699d3dd96e3364ee0cd2123ab6808930c6bc28a5dc307880" ++
            "d1ab4b03bcd6178a81b8ad52aafffbab387d40352dfea526abedca016c87e9e5" ++
            "6ccc4c88e80f579da015b979bcdd88618b2a32ce072918b2e223535359f1ce4e" ++
            "aba5e692e6296b2140dc2304092ebd6f136a48092b3849082b57e70c93b54db5" ++
            "5045dd6094ef3d2cfa8bc9e2fd2b1bbe0c7c603ad38d3f40c9eac8ae5e28cbbb" ++
            "031c38d93d3b2541d94eab3a1e8992a444ee4ce7b8d08c0b9a4f623d32fcba14",
    },
    .{
        .tc_id = 11,
        .valid = true,
        .msg = "7878787878787878787878787878787878787878787878787878787878787878" ++
            "7878787878787878787878787878787878787878787878787878787878787878" ++
            "7878787878787878787878787878787878787878787878787878787878787878" ++
            "7878787878787878787878787878787878787878787878787878787878787878" ++
            "7878787878787878787878787878787878787878787878787878787878787878" ++
            "787878787878787878787878787878787878787878787878787878787878",
        .label = "",
        .ct = "7efb69f1137d6a6e813b7ab75bf0400b3d07a442b88ab048675dc06b0215fc1a" ++
            "2e033263ec31a6c1d2eac56cb0470d69022a48131d1f000bbed70586b80cf635" ++
            "6465c8834daced7ea2a5ff8ef9c44d5ab828ffbf0556a6394752a4a28a70cae2" ++
            "0084e1236f042f6c29de5cb34ef73acba5abcc7ccb3a26342701df3b9daa945d" ++
            "9fa5bf0b9b10306655e56370183f50fb8321f8f0cd1c72114791fca5df216629" ++
            "6b509b01a0b291c46110787cebe69d41b3b1e89590bc2f5e5d49ea24ae0f1207" ++
            "eef1aee54b9760553e80c5506a8a8a75732e92875025f0bfd5ead71e4340c8a9" ++
            "fa16dcd5a7dc96d8c4a7dc4e91f47a69366445c4695c8bad578ffe52bb672f65",
    },
    .{
        .tc_id = 12,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "287d7108a1c6e7a18acb0045b20c57cdf2ac03456b44942764a7a9e9fdf3db48" ++
            "1d7e202e4c8d733b56b9c1e93d71e791af8325c9363df789b252a5ed0eddc79e" ++
            "76fa41c2cb0a35618398217a390a5e6d99eed905d5554d19c1cf4e30bdf1c2fc" ++
            "c5148b641d71b3f1977b63d232648ddd935ec9499a53ac2fbcac55f462e91065" ++
            "adaa018a39c453ba759bd68b454074153421e2ce75cf149f748b5b84758df8a4" ++
            "23d1c50c880af863f2a6df3cd465ca36aa2152b5771f3d507f4a4dd9f8006d80" ++
            "eca23537092287976f218a90df1e16d889fe31e79f7309f3224f613e9b52479f" ++
            "e73b7aad915319a3b62a5936649f7d015d7b09f7fa9f454f78a7c3dd4bf791e0",
    },
    .{
        .tc_id = 13,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "8b65065af82770625d24917d13fd97ae13247cad97910a2651f95800165b76cc" ++
            "34bfe06cbf8c31a7d7ab4f41e05c45a25b90c606378c8e49c95a15ca11ae37e7" ++
            "97a00f1b2680a6958c54396be4e1ceedcabc58d9f136b36867a2fefe648a9758" ++
            "f49634bfbcaa48717a116cba58c27539be10c56911aabe013e0329645e830842" ++
            "3c3aa42e0c9b1f4b5f546ddd9f90bf4d007dab52ac3879db755e4f2b96db5cf0" ++
            "1950f39076f261f50b1bae137be500b03ceff6ea1bbd80b33424f7faba5cc6b8" ++
            "6670fcb7db1a9b3c58bdfd7b75ba9f3ebd34ae32d320c757020a7324df7d3985" ++
            "bccfe0e81bb7f61bd98cb37219312299b4f274b2c90c52a8e1790f52e8fdd768",
    },
    .{
        .tc_id = 14,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "356e91db9bd932c7b5726da288e2620cd79667c2e1d7aca562331ceaa6e4ab47" ++
            "665213ed75579abb147728bcff60787c95107f5be787c42e714d51627fcc8b4e" ++
            "a71c232c0c80ce6163cd0fbfa9dd7e8c1990176abc2705f4ffcf1d5c62393eab" ++
            "1c0ec8a653a90f27a968df8f4af622e96f663fceead8b0bf5dff65cd657a72b9" ++
            "c33265c5c2a8f7f9c614b9c2f8a95246970e6a778aca4b12552da47c274282ad" ++
            "9205ecd2264ae3c649597beaa35c141910e84233776d419448f55019a84e199a" ++
            "4867d68bf213f47b0316d50079dab77299fbbe7fe8929906461c1103a97c2b3f" ++
            "1633c8ef03e820ec675e331cd1fda8ebfedf541d0f2b571f4eaf292ce0ab14c1",
    },
    .{
        .tc_id = 15,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "5a6efdd2d211d50366885e177190ce1621ba110ee46530bd083ba76ed48992d8" ++
            "5efd8f9ba964eb33e596e0c0bcb545f89e2c9592ed18495e8e5df1866fe30b27" ++
            "522a3ad9cf7124c4aa23f7c925900613c50b7c18872b4537a750419ae128e913" ++
            "e9a2d87c219e2cd01132972298028e54fe394ef9779d04543c72eec4c5732cad" ++
            "ff0b954964706bc4085722b0c595162d11793ab29754837bf5d324e21814ea24" ++
            "b12fed441f20d22148ba5a987b6aa7c7d4ab5a33af8e6c9096c29777cb0d5cfe" ++
            "938a6ed5d30936a5a8f5fc435df14d1c439d1b9d274254e7b248bd20d21dc465" ++
            "2c1605d5a2929db018bd45794a523b217fe0a9a6b0704197ba8126fc8311556f",
    },
    .{
        .tc_id = 16,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "52582e10264630e1584155f5e970b8eda9108a87370861cda12ee773411cf556" ++
            "db328c8a2a165d10f6f969ac61b170a75975fbdf9319d13c9535f30d621db19e" ++
            "41da3a04fe40874caf779c8f03bd5d1892e52925b183c118446ed9a335e9c1dc" ++
            "4519fb1253215e5f8d8ee6d49c0167af9d5ca5b1ace067af573e0be9a61beecc" ++
            "dac37b0e54f6b0f70576cb8a400d01136357a8576e81c119d3dd91c7b5cb3436" ++
            "92a810362e1e6dc06c1746e071a903a2856b4446f10f78c670d617e5e24dc5c0" ++
            "e45caafbf8ffc4af6b3ef998fe1bfb59aacb16d98d7e389679939861a6722c4e" ++
            "29af731da99d17058d7a12ead0d3d576de796ad2ad596feada4c091f10748536",
    },
    .{
        .tc_id = 17,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "4b4546460b54697beb899b54f474079169b4f7e79d0299586d821bd9091e9c5d" ++
            "2603b96c1aeb2924e887b15b211b07a657a85629932f97f18acd5a9f15684c99" ++
            "59fa41a6d1c10eeca68b7b95179492e80927860b7fadce3eb4e1e8610adc709e" ++
            "25580d8c7ad95af1de3a94b4a09e3078b86e88ae9630388711d20e28c801131c" ++
            "d1f924dfeddd85a9d404ef5db9e6a887845b5aa4763fbb72f259985ccf7ee6fc" ++
            "8329bf1ded74e5112f8c16df81e8038443df4bacb2eae1b06a48f178cdf22579" ++
            "41ca5887db4dc5135f0a2d050f56ac94ad9ffd4a13925c85501976937e723979" ++
            "cc31fd48c4d68d06e4c9cee53517dcb18da61fe4347658df495508d6ea9d7282",
    },
    .{
        .tc_id = 18,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "3f5e00347c36ceb79f400effcae92d331aa9f52539041c50dbbc6fd071912912" ++
            "692a16353378276a2c1596358c46f6232434a95a99c573d0b83e4a6e970a73e9" ++
            "9ca13d734506e2a2a56744b1872bffd501a80ba7cf5494df6ff9b421cb10247e" ++
            "11d19ac9e60afe0dda87cb351c21ba554ea50b70f6eee4ffa949ae38694ef831" ++
            "020d4e599c6ff4493d07c7b6be06453b84143813a68dfe0fada2317a9f4040a3" ++
            "cf6308090b6bfaca36067312f41bc0c4c01ac00fdb5aee4395b04cdff82cb433" ++
            "b01cd3e70daafc7807b2f770226699e7535124a453f7ad2653bfb7cfe71e120d" ++
            "c37ba88a5be347ad134351c11ff1019b7e42d24b7a3890a8424fae53a10c0e11",
    },
    .{
        .tc_id = 19,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "a166bf7b5c2cf1896c0b924a69233a0a585bd47ed7f2330654aa68806deb0ff6" ++
            "8c6475050ab45c691bbbcc58dbc2f5c817729e8e195ebd39d48bd5e14977abae" ++
            "0829636831655917fb5a758fb43a8e505d6ce595f625970685f7ec81cb559221" ++
            "0f5d68c6e2e1ef26b4ef8c92bf44f077e1d5099f379cb8120ad185bf07877979" ++
            "ca81f251fb81be0ad3c14f4d7885fcec496f80033fd4279b6830a20cbdead27c" ++
            "0967e28d1e06ef4bd7ba89210ec0d696274a187dc2f13212f5adf06e9450eca3" ++
            "98325cfda73431036ac21b087d373c9f575c941f8cb078961176e31859a61c49" ++
            "baf8ff4f817a11010448d6a0e40dcede1a5ac3befa4c6e9d9d67d8e8fd8b6de3",
    },
    .{
        .tc_id = 20,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "75829ac4d97848dfba21c1688e936cfc736f53fde5b91d5330b63a9968dd4f51" ++
            "c2f529fd8d8f84e4a908196fcc5deba21b5c7300d7381e07c4e0ea2184965169" ++
            "cc9464933ef5a840d86b1dbcc945c7547d9eab245ba64d24946a75961161c2b8" ++
            "f417daf11b163b1e5a5b02d45341384f37755248fa871e6a82f948ad6292f114" ++
            "45bf30596dcccec73a441cea5e5dc470016309a83b6c8f158536687ad2734d3e" ++
            "a1562d46e23bfe8cab498d19b0b104d97182aacf852b6db3c4670109b81af1bd" ++
            "99b483d92b3e4bd813edfa4d0513214dcc5bb4da768e86007c22f11e5fe6f4cb" ++
            "60b909958fb94dea660d3fff0b99db15c2d2e6c8df7478330dade8c517b90975",
    },
    .{
        .tc_id = 21,
        .valid = true,
        .msg = "313233343030",
        .label = "",
        .ct = "8e5f01ff0c1775870715fd0366a8748531f8b00803df35e0e2308db63bbec4ec" ++
            "a4e093351876b794213b904e5dde284a82d74abfcbfff94bc9a8300bea99edd0" ++
            "7fe97d6e0b11219f85ac15acc404d37d3da16819a14a438f3f72f8178b312526" ++
            "232386e918a8a7e11fc38f4668c499a00480cf9d2d75aabc0198d3ba9ba345fb" ++
            "a9105c6564df5f6ce796f14100d186abffe4d83d57969c1caddc7c7aa340b4d1" ++
            "bab23d9b3982278328ddebe648f5c52588738f3c56a88b3f34c890c03fafc27f" ++
            "485a17677a53e974dc1dd86f463a927f4328ac51bbc61705ae8abd7f45628957" ++
            "489e2defd8e043b955b118fb2a1c407d45893004aae0f945f06add1e45b41a03",
    },
    .{
        .tc_id = 22,
        .valid = true,
        .msg = "313233343030",
        .label = "",
        .ct = "50c23e2ad6e3f3b10a5716cbf60efcc9f66d2c6f17bf050ba0153b877ba2755e" ++
            "8a0d54060034562266155744ef80547b8af777b0ff764fbb12baae49d02b4f6d" ++
            "65b6cd8f0a397839101d32ae163ff2e6072748d6b8017e5e73e332d53f4e91fe" ++
            "6233a82dbf54f3146b489803575c5ea37ab55a9ea7eae47ad4f1727d45822b56" ++
            "9cd6e5d4b6ab759850948186616b5da2a9a316f57d899f91934bbb27edcdfa19" ++
            "532ba1c01f3724738daffdd88c9a18562ebcbc49185b0a817407903476d442c4" ++
            "24c81b63aeb8f9d1b184756e0cc0a381eaba45a85c8bbc6770fd047ff1a6404a" ++
            "384599fbbd6a40b212a066e23f6a15cf13e42c0ea88c710e4d70c612074968e5",
    },
    .{
        .tc_id = 23,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "3f92a694661cae336cac7a3c5a6f67e0655d10218a64459739ab9664f2cec589" ++
            "78939512df621e6b92fe3429bb22c08b5103da648a7719e7e95a04e6b6160154" ++
            "6955825d60f4c517619f851780ad17f1b8a955cf8c7f1a5e26ca4a0cc19cca75" ++
            "1d0790d56e1140a4705e19274f638b7c16d9d3e423a7f787d02699235e3e9e4d" ++
            "543a954f9b1bce5411c8ebdcae86a4bb86c66818a0bab51a2b00383b318e53d9" ++
            "5508bab1b19e388cd5a03cdceba0f7176c1782e19ef62cff69352d444b1ce0e1" ++
            "f339e96d8a65c07aa37f5f2cf33867f6c496e0da6cd79b3e2183b57064ce21a1" ++
            "b92072702e555a82cad75107fdfd8bd5e7ea5f119cfbbc1770e962fd0b781aff",
    },
    .{
        .tc_id = 24,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000",
    },
    .{
        .tc_id = 25,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000000" ++
            "0000000000000000000000000000000000000000000000000000000000000001",
    },
    .{
        .tc_id = 26,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "a2b451a07d0aa5f96e455671513550514a8a5b462ebef717094fa1fee82224e6" ++
            "37f9746d3f7cafd31878d80325b6ef5a1700f65903b469429e89d6eac8845097" ++
            "b5ab393189db92512ed8a7711a1253facd20f79c15e8247f3d3e42e46e48c98e" ++
            "254a2fe9765313a03eff8f17e1a029397a1fa26a8dce26f490ed81299615d981" ++
            "4c22da610428e09c7d9658594266f5c021d0fceca08d945a12be82de4d1ece6b" ++
            "4c03145b5d3495d4ed5411eb878daf05fd7afc3e09ada0f1126422f590975a19" ++
            "69816f48698bcbba1b4d9cae79d460d8f9f85e7975005d9bc22c4e5ac0f7c1a4" ++
            "5d12569a62807d3b9a02e5a530e773066f453d1f5b4c2e9cf7820283f742b9d4",
    },
    .{
        .tc_id = 27,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "b056e2513c7c470d897032d406e97b5946dcad52df1c1650d61a1d7b0af59e8c" ++
            "faec4d9e834d06d819b92a7d440d277e5039ab8aeff25043e98b281ae6ce0a91" ++
            "f8dfbbd1b4998fe5481671381b6a3952448b617ae606f06a0143561a040edaf3" ++
            "c972e611bd7cb814aa4761d38e4a007ca65af8fde6eb25d919d8bd9273cca762" ++
            "2984aa27994d049612424547775c5df75483962143522d075b8c55ea61b04583" ++
            "eb4c0358f9fbb902dedff30b7d8592b57094df4f6345668af53d1aea86fb36dd" ++
            "69b4434bacf8fc12c13802f5b03551ba8f207d4060a9f56e6b7e18c766eb82b6" ++
            "ce6ee0747fbe785c3c1c25fe7fb87de50032b172129fa41a69c3ce0e777ef10f",
    },
    .{
        .tc_id = 28,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "6ea4320bc5bcae709d0e4b9d67e7f0c248a65c5bc0762910e220ea96bdea088e" ++
            "20ce7ffb726a8fd87fa363249dc0ace75fdbe025b270dd72490cb164c4683881" ++
            "17bd95624bddfb70c1f07f98a6b9ccf9cee3d2b5f5b3e79a6664568a788b3f10" ++
            "02fc9546d6b3a0fb5f3cfb14f70785dc542dbbbaffbb3b791f0a5906ace090a3" ++
            "c29d123db768ecce56f0dbf99956f070ce2ebe8209c2ff6de6064ac6247f81c4" ++
            "064960c516f684f9e740b00f361844d9c1bcb1553bed9b297462e8badd3d431a" ++
            "09b62c773b0071a8d734aae4de04bac45b7bf8555471e937b0a36f0c1bce595e" ++
            "c9b3d366c9109319a3501156a08c21393e31fcffa2c51b242dac9f813c8f9686" ++
            "00",
    },
    .{
        .tc_id = 29,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "",
    },
    .{
        .tc_id = 30,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "00000da290b0bf71a1141b2adc62b5b42b07fc52520cb05d1f39ccca7b7c22d3" ++
            "79a6c2f2d93143d057050140527a1e5638243938b531ec3de7014b0151301e49" ++
            "b9fa433482a02abdfd94193dc9c70157e557776a69ded01ecbeac405133595c6" ++
            "1165a428b6284729a4746b47d2bbaca9d7432c3b5693591cfee488eb3c68ddb6" ++
            "cde0dd61cfc6952423f994abecee34f5683732b29934a2c498ad48cdd30c1491" ++
            "77189f48eefd9cc7232df18be11ff5f7e3af7319e3115997c599e2d8f7f4f663" ++
            "dcc40032d403436d3058a5ea66473660f0e195281ec6eba997d2a951ca6ca5f3" ++
            "c112715c89da1d3dfb20a21940594ed10ade90ed7452b753757d7241cb8a803c" ++
            "373a",
    },
    .{
        .tc_id = 31,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "0da290b0bf71a1141b2adc62b5b42b07fc52520cb05d1f39ccca7b7c22d379a6" ++
            "c2f2d93143d057050140527a1e5638243938b531ec3de7014b0151301e49b9fa" ++
            "433482a02abdfd94193dc9c70157e557776a69ded01ecbeac405133595c61165" ++
            "a428b6284729a4746b47d2bbaca9d7432c3b5693591cfee488eb3c68ddb6cde0" ++
            "dd61cfc6952423f994abecee34f5683732b29934a2c498ad48cdd30c14917718" ++
            "9f48eefd9cc7232df18be11ff5f7e3af7319e3115997c599e2d8f7f4f663dcc4" ++
            "0032d403436d3058a5ea66473660f0e195281ec6eba997d2a951ca6ca5f3c112" ++
            "715c89da1d3dfb20a21940594ed10ade90ed7452b753757d7241cb8a803c373a" ++
            "0000",
    },
    .{
        .tc_id = 32,
        .valid = false,
        .msg = "313233343030",
        .label = "",
        .ct = "a290b0bf71a1141b2adc62b5b42b07fc52520cb05d1f39ccca7b7c22d379a6c2" ++
            "f2d93143d057050140527a1e5638243938b531ec3de7014b0151301e49b9fa43" ++
            "3482a02abdfd94193dc9c70157e557776a69ded01ecbeac405133595c61165a4" ++
            "28b6284729a4746b47d2bbaca9d7432c3b5693591cfee488eb3c68ddb6cde0dd" ++
            "61cfc6952423f994abecee34f5683732b29934a2c498ad48cdd30c149177189f" ++
            "48eefd9cc7232df18be11ff5f7e3af7319e3115997c599e2d8f7f4f663dcc400" ++
            "32d403436d3058a5ea66473660f0e195281ec6eba997d2a951ca6ca5f3c11271" ++
            "5c89da1d3dfb20a21940594ed10ade90ed7452b753757d7241cb8a803c373a",
    },
    .{
        .tc_id = 33,
        .valid = true,
        .msg = "c4fc4b065f4595751c7ff8bb99681d505b7d0f1730d404617940f4b5c3b01979" ++
            "ffcffd19e86f69450e5fc14d9bc27a1f39734fd5f8f663d2d87c444e3e15da87" ++
            "64709909679aaa553d98ddbb1ad7dcc8be04bb8751570b4e6cdc7a8f56b09a4a" ++
            "f43053a393bd8f947d7625137e6d84f9b9c727475a98ea22efcf679ee0aa5258" ++
            "da88a08afc53bd8bfa19b0131d6f676fe198a9c6a1f84174fc69ccf8e34e3617" ++
            "f8ff6c4192075cd6668392523fbecedb27578e591dead78c80a89be589a1",
        .label = "5a3564e9482a072bd99d0306d69a7f4595c49fb9c06b72250eed2b50ceddcc4700000000",
        .ct = "18416ff48c3a78bc85e1f483d546052d84deac02ce86fcd197215f227b6dad58" ++
            "bc19394f46551111f858b08879bc37c620b1e81ebac4c75fdd71713ce75c2429" ++
            "3fa39caf46294d28bf87a46da9a769a304157ea1fc71afc3bfb790da32e84d81" ++
            "2a8946d1b3d211fb6972b3fe6674496b2d8056c1503d02fd4c2e607bfb1e6b26" ++
            "b35636b8b823757ee9ba3795d3af2dd8710b0a6da4dbb430bc69dc089f1563d3" ++
            "4f0d79431d63e7b8d94c8234649b64223d1e0be17463401184a096feb9c81e22" ++
            "6eec26c7e9f3f4357536633029ebc0349bc136d1206c6064fc51b6d2e79578f2" ++
            "b26439c5b3f6ffe1b515740b3c4b94a49430631292968eb50983251bbc7f0f89",
    },
    .{
        .tc_id = 34,
        .valid = true,
        .msg = "03fd61590ddd05555a6d46d1e8925293fe46fa168cb06135c2e7c8d36551187e" ++
            "62016f40f3eb31751f3690f5da1aaba5c16ffa650b2e6c25f3763fe324929c4b" ++
            "ecc7fb28a383d66c31973c72eb13ff8c87a92b495f6f0619290f8675e9889f49" ++
            "d30d5e77b2115e8805eeeb1aa9324843a75e0bbe70538eefb7978a0ea7beb211" ++
            "e67bb075981673517518586eca5b04ef3ad6a3a978605fbc0e67af7fe412acfc" ++
            "b550d20c9900f4d71d7829a107cc51d663db54c57116959998f3946b4d43",
        .label = "b503d03521b4ffc4b855c94e911a6117f04c76c6fe8000f8031e705486ae641900000000",
        .ct = "23ee3b4df8ac632078167f2f97a736469c6e6b39ced4ddc552d31f0fbc7ccb47" ++
            "8adabe56cac20cbec1a0084125aefde0bdb575d68bd74cfbdf5f3bfb4401fa57" ++
            "3645c223568918aa911c1f5a01b3b0903e91d82e8c04194df4bdc5facb6959b4" ++
            "df23593c7925a827f029064c75a4bc3d2899649025670e70f3e01336fe961664" ++
            "563a3bb0c7bca66d7eed48326746a060c5d3f18a160abce399917ab2e2386d0f" ++
            "1c2d7c9105d16befc1b0bfd72606ec300a777ac550b1b0b807b7e46467db5bfe" ++
            "0eac8bcbebb2df47bc65fe42174368595b72650b770f47157d2d14c71cebcaaa" ++
            "5cf567ab803e2bcff5f4298c06b1983757abe02faf4c7c5f9141aface72ab98c",
    },
    .{
        .tc_id = 35,
        .valid = true,
        .msg = "90fd851c721e936df0134ce13f2b7f4469d58f69f85f4bebe2726123cc742c1c" ++
            "43293f85f50b5c6d220f40c387a1f2bb2704a16508e267c6c4324a82191170e6" ++
            "7cbf57f56dc02a706e3373e9dca1ca0f7703804c0093e9f8a2ae5502d2ccbf26" ++
            "dff3cd179b5b8f97959d5d2a9400b31b01ee09caa6013d198beb7e0979aed526" ++
            "3974591cca36ceceb252110e61bebdf0272386f9571be79fe3afc8478eb9e715" ++
            "5759ed20e2a2e537d98aeda18c374ed9b48be8624984ba4b15bfffff6cc9",
        .label = "3bd80a6378115c0c946b4e3af28c6c96d1110621e21e8633416e9c8ef0a73d4000000000",
        .ct = "94f4edda147a95cf29bb0402d0413e5421b5ae347c31b2ec3239bd808c4e5b60" ++
            "9d0ce9d9c3a12e47eae6c5fe319288553ba25e8932d644a6387087b4e495ad4b" ++
            "c124596d9440ddd5376f2c1844e61a7c51bef528ad20065574198ace92d3402d" ++
            "cf4df8ff5d68c06dafe9302da4e075ab0e011bfc1bbaa55b4cc1bc30dc9b1045" ++
            "39c21d60b6fc7044e0242591360751fbeb2883099602a900cb5320195cb70718" ++
            "19dbce2667a7532aacb2c9b96f3e726267b709c5c0877280f5d4efeb5d4155bf" ++
            "8751f9560db4bfaf8150a8f27b366c3935860aeb106bd88914b6bccf35bb6eaf" ++
            "9217254e6dacd88f0f1182d6cbe25635d4d9ad76a06687d2527ed7d9cbf50803",
    },
    .{
        .tc_id = 36,
        .valid = true,
        .msg = "0cf83d297f20f527983f3111716a68d0d33d97ee4f5d1822c9e5382398542bd5" ++
            "32316db29d8a8f92bacae063aca1c1cd9bc272fec688b3f67956c662a5b2f895" ++
            "509fe6f2406f0674afb0f0472aa205a7d55a092a5ced1b1c1b92a7b93f9c6954" ++
            "40a3257e007949d27098410454d4e39612c7dcabc85e19f3421734bb2717de00" ++
            "c041f569e8d43006005960af8f573e13867911989a4c678da8f15ca0278ebbb2" ++
            "1742fe33b3613f22afca45ac09f815b50155ecab6eb07806bdfef37b5dd5",
        .label = "48915cebf2a2ef9e5d5b92cce033b60456d72af1ba54f88f5074a36a643a317800000000",
        .ct = "68825b60b53cc0bbc92e4ce994b0dd270bad0eb657e41acf26a9e3161c5254e4" ++
            "bd38b03e90d7453424e605a372bc185f3ae6ba9ff58fab0cc4c1cc158d7a1e8f" ++
            "1f0b30ac08789f7576fab2dae7e86dae60d9af793dc1b400c2d25a9d3357ba0d" ++
            "27361d74a1b4e1445147a45875901d70f3190a0b34defbdbec1cb9ed3014f15a" ++
            "1a0f9000d9b224fba944e791d303d816bafeb8e65dfc6d740d04719c4ab36c4b" ++
            "bf4ebea5fc45ead338825fc5a71dd6c25f8d8891a4f8d6e0b35483c75c1bd645" ++
            "c3cbe9dcf5a17ae5cd2abdfb132b2b37102122a9bfc42ceb3eac98f2af39905b" ++
            "9cece5d122b70c95239062ceeab798691dd2b88028047924d5ae814df78d555b",
    },
    .{
        .tc_id = 37,
        .valid = true,
        .msg = "2124d6fdfbbf77ac89f50a235b0af69edbdbe9ef3fcde36441d7022afdc84344" ++
            "31b893eba822cb82585384e36298df45b4b4415a3bdc494604305272f5e988f2" ++
            "cc14a56043421557d5e5dc958fd771e4d509126656d21222cb8e2e1052ba3828" ++
            "6c5e3d0be0f4b1c978a61bd1e3652ccb63fea82ec46d6b64863c00b93a3243e2" ++
            "328f70f692aa65f73976335eec5b29a9542befa03d5e82aba9dc285af0913382" ++
            "d67aacd513bbf6f5095e4d5f9b5ebfb5ddc25cafd888addf9ffa068bd4eb",
        .label = "02be339a2b399ffeaec99acfd80f50ebdfc8fe3021a9a432ddd4134b3466b4a800000000",
        .ct = "0ed3b1f6a9b200147e535042353768280244b3c831215928a2b2103df02b3613" ++
            "f43ecfdecc6a8f61ce0183b8c60980f82c3dde3a731ea25a0ca9b89e5f68a7cd" ++
            "6cf6c6475f591f24b7a89a885a46edb0ade49e37665219a6da9afbbf65594391" ++
            "2636af85e0bc859f43d3c48b4e77c9d1c0d641a21fecf4957185b805aeb908c6" ++
            "387c9d1c8ad85a166c075942f0cf68ca70f8174a9d2a4e5589c7005e2c423ff9" ++
            "7c97a208da51d9adc0cb4588a257c0a1d0feb02eb050f9980309abd09258570a" ++
            "b2c8186cc357a9f693107c84855ff6ee7936b71980de42883e3ee7c1c6ddbe03" ++
            "d16a1f1c5bc5f987e6de9cab329ed7a31b59cac467d7b6432cb40f616ac9d4a8",
    },
};

test "Wycheproof rsa_oaep_2048_sha256_mgf1sha256 vectors" {
    const key: rsa.PrivateKey = try .fromBytes(
        &fixtures.hex(modulus),
        &fixtures.hex(exponent),
        &fixtures.hex(private_exponent),
        &fixtures.hex(prime1),
        &fixtures.hex(prime2),
    );
    const public = key.publicKey();

    var msg_buf: [256]u8 = undefined;
    var lab_buf: [256]u8 = undefined;
    var ct_buf: [rsa.max_modulus_len]u8 = undefined;
    var out: [rsa.max_modulus_len]u8 = undefined;

    for (cases) |case| {
        const msg = try std.fmt.hexToBytes(&msg_buf, case.msg);
        const label = try std.fmt.hexToBytes(&lab_buf, case.label);
        const ct = try std.fmt.hexToBytes(&ct_buf, case.ct);
        const result = key.decryptOaep(&out, ct, label);
        if (!case.valid) {
            try testing.expectError(error.DecryptionFailed, result);
            continue;
        }
        const plaintext = try result;
        try testing.expectEqualSlices(u8, msg, plaintext);

        // The same plaintext encrypts to a valid ciphertext with any seed.
        const random: [rsa.oaep_hash_len]u8 = @splat(@truncate(case.tc_id));
        var encrypted_buf: [256]u8 = undefined;
        const encrypted = try public.encryptOaep(&encrypted_buf, msg, label, &random);
        try testing.expectEqual(@as(usize, 256), encrypted.len);
        var roundtrip: [rsa.max_modulus_len]u8 = undefined;
        const opened = try key.decryptOaep(&roundtrip, encrypted, label);
        try testing.expectEqualSlices(u8, msg, opened);
    }
}

test "RSAES-OAEP-SHA-256 matches an independent encryption vector" {
    const key: rsa.PrivateKey = try .fromBytes(
        &fixtures.hex(modulus),
        &fixtures.hex(exponent),
        &fixtures.hex(private_exponent),
        &fixtures.hex(prime1),
        &fixtures.hex(prime2),
    );
    const public = key.publicKey();
    const msg = "000102030405060708090a0b0c0d0e0f";
    const label = "age-encryption.org/v1/ssh-rsa";
    const seed = "808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f";
    const expected_ct =
        "15720cffabdc84a7ec30960d29cb9a5e487a5edfeaf64720792ff7c37fefe469" ++
        "6675aee3532dd66f1b439e468db6e235a1eea806bda55944be43303b22067ec5" ++
        "f5ce9234915375a41a3bdd74ff87f6d331cc7de5a297cd1cbdd69e3c0aab5714" ++
        "1959a2ae3de44a6864ad8d8af7ec8ec521cac41b0bbac88be995a8408ef57dc7" ++
        "da94e317876914a0876e38ae1ae6d5ab885da8e08a1b34aac42ace66d378df7d" ++
        "6e293af92a5745501e7bf7f86498366566aa175c8dd124c8930864577ebcd45e" ++
        "9379f5e47589bdd6e9d55c72e871d43606ff05123fb317bc613b0d64f2055651" ++
        "34ae4e83fd58b904a6430f181f7efeeb58e9864e990e30269ce3e99555c913c4";

    var msg_bytes: [16]u8 = undefined;
    _ = try std.fmt.hexToBytes(&msg_bytes, msg);
    var seed_bytes: [rsa.oaep_hash_len]u8 = undefined;
    _ = try std.fmt.hexToBytes(&seed_bytes, seed);
    var expected: [256]u8 = undefined;
    _ = try std.fmt.hexToBytes(&expected, expected_ct);

    var ciphertext: [256]u8 = undefined;
    const ct = try public.encryptOaep(&ciphertext, &msg_bytes, label, &seed_bytes);
    try testing.expectEqualSlices(u8, &expected, ct);

    var out: [rsa.max_modulus_len]u8 = undefined;
    const opened = try key.decryptOaep(&out, ct, label);
    try testing.expectEqualSlices(u8, &msg_bytes, opened);
    try testing.expectError(
        error.DecryptionFailed,
        key.decryptOaep(&out, ct, "wrong label"),
    );
}

test "RSAES-OAEP-SHA-256 bounds and unified failure" {
    const key: rsa.PrivateKey = try .fromBytes(
        &fixtures.hex(modulus),
        &fixtures.hex(exponent),
        &fixtures.hex(private_exponent),
        &fixtures.hex(prime1),
        &fixtures.hex(prime2),
    );
    const public = key.publicKey();
    const seed: [rsa.oaep_hash_len]u8 = @splat(7);
    var dst: [256]u8 = undefined;
    var msg: [191]u8 = @splat(0x5a);
    try testing.expectError(
        error.MessageTooLong,
        public.encryptOaep(&dst, &msg, "", &seed),
    );
    var short_dst: [255]u8 = undefined;
    try testing.expectError(
        error.BufferTooShort,
        public.encryptOaep(&short_dst, msg[0..16], "", &seed),
    );
    const ct = try public.encryptOaep(&dst, msg[0..16], "", &seed);

    var short_out: [189]u8 = undefined;
    try testing.expectError(
        error.BufferTooShort,
        key.decryptOaep(&short_out, ct, ""),
    );
    var out: [rsa.max_modulus_len]u8 = undefined;
    try testing.expectError(
        error.DecryptionFailed,
        key.decryptOaep(&out, ct[0..255], ""),
    );
    try testing.expectError(
        error.DecryptionFailed,
        key.decryptOaep(&out, &@as([256]u8, @splat(0)), ""),
    );
}

test "RSAES-OAEP-SHA-256 round trips on 2048, 3072, and 4096-bit keys" {
    const keys = [_][]const u8{
        fixtures.rsa_pkcs1_key_pem,
        fixtures.rsa_pss_3072_key_pem,
        fixtures.rsa_oaep_4096_key_pem,
    };
    for (keys) |pem| {
        var loaded = try native_key_loader.privateKeyFromPem(pem);
        defer native.freeEcKey(&loaded);
        const key = loaded.rsa_private;
        const public = key.publicKey();
        const modulus_len: usize = key.modulus_len;
        const max_len = modulus_len - 2 * rsa.oaep_hash_len - 2;
        const seed: [rsa.oaep_hash_len]u8 = @splat(0x21);
        const label = "age-encryption.org/v1/ssh-rsa";
        var msg: [rsa.max_modulus_len]u8 = undefined;
        for (&msg, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);
        var ct: [rsa.max_modulus_len]u8 = undefined;
        var out: [rsa.max_modulus_len]u8 = undefined;
        for ([_]usize{ 0, 16, max_len }) |len| {
            const encrypted = try public.encryptOaep(&ct, msg[0..len], label, &seed);
            try testing.expectEqual(modulus_len, encrypted.len);
            const opened = try key.decryptOaep(&out, encrypted, label);
            try testing.expectEqualSlices(u8, msg[0..len], opened);
        }
    }
}
