## NumPy's values for `mean`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const meanCases* = """
nimarray-reference 1
numpy 2.5.5
function mean
case float32/n0
tol 0
in x float32 0 :
out float32 - : ffc00000
case float32/n1
tol 0
in x float32 1 : bf213b15
out float32 - : bf213b15
case float32/n2
tol 0
in x float32 2 : 3e625be2 bfc1bc10
out float32 - : bf257094
case float32/n7
tol 0
in x float32 7 : bed06a48 bf943f3b 3ed05ce7 3f9ef57e 3fbf5e7c 3facb709 3f329142
out float32 - : 3f049729
case float32/n8
tol 0
in x float32 8 : bfc40132 3f90f462 bebec4ce bffee315 bf7d5e50 3ef1e7cd 3e84e67c bf3dca4a
out float32 - : bef0c0ea
case float32/n9
tol 0
in x float32 9 : 3f8ae862 bfc912de 3e868af9 3fc785a4 bde82a09 bf35c312 3f906776 bf41fd02 bef9929b
out float32 - : 3d33f90a
case float32/n16
tol 0
in x float32 16 : 3fd4cae0 bf811518 bfd42068 bddace8b bed06503 3db719e7 3e8c104d bfb67691 3ffeb8ba bec72541 bf665da3 3faa0cec bfb5597e 3eb4cc7b 3ff3a886 3f3cd78d
out float32 - : 3d8389c9
case float32/n100
tol 0
in x float32 100 : 3f103e4b 3f7f544c 3f715570 bf726b7e 3e28f6ed bfecac08 3f880d21 bf285ccb 3fd0fcc7 bec9716f 3f5993ca be9d451d 3d1b2705 3d886394 bfd25193 bff52a05 bf443fcb bfc7b196 3f7b999b 3ff58bfe bfcca444 3f31bcff bfbfac48 3fc4dcc2 bff4100c bf282c63 bf679ccb 3f589478 bfa61937 3fedbc60 3fe81ca5 be119a97 3fce8576 bf3fa5f8 3f7ce03c 3f190fab 3ef05ef3 3fbe651d bf891c9c bf79731b be9a8d32 bfe7d9ee 3f056f40 bf8a83f8 bf9a0b8e bfff4671 3fc6ccc5 be3bdda9 bfc76497 3f13bfa3 3e27bdb9 3fd70c06 bf48b262 bfa54799 bfb77b0c 3ff3edd8 3fe985ee 3efd4c69 bed03cd5 3eb8ee78 3f505095 bf899d80 3fdedb19 3fcda967 3fb444d4 3f2c742f beb6dcef bf9ac37f bfeda3a6 bfd9b3db bf28b318 bf9a255d 3e9db789 be9581c0 3fbb365f 3fc9b0e3 bc2ddb85 3fa3fe0b 3f819d63 bfc6891b bf9213ec 3f5e9318 3e7f4129 bf8a9642 bf694675 3f11eec4 3f01ff28 3f79af36 3fdaf2b4 becd4365 3fc0ece1 bf82c3af 3f91bdde 3e44c629 bf96a14a bf8a0598 3f4c1ddb 3ff00a7c bf4fbba2 bfd70094
out float32 - : 3b760ea4
case float32/n129
tol 0
in x float32 129 : 3f34d566 3f088492 be60c5ba bf8dab9f bff0ec25 3f90d11f bff08d4c bfd5a721 bf935d3f bf16bc55 3f65c47c bfb743f7 3fd2e0d4 be52189d bf4b907f bdcb5b72 bfcb1ee1 3fec0298 be97cbce 3f847d48 3ff8f1b4 3f52b674 3f2580d1 bfe51557 bf4dd0ad 3d3beb88 bffede53 bfa379ba 3f621a79 3ff07077 3c552355 3e1d99a5 3f920f09 bfd59604 bf6130d7 3f47d6ae be5e3060 3f07637a 3ea1fe40 3fcef082 bfd7482d 3fdb45c8 3fe708f0 bfc6feaa bfb3d490 3fff8ae3 bf520f44 3f9df26e bf0eef35 bf76850a be598999 3ff26a8d 3fd0d49b 3f8eb9d0 bfce6fdc bf3ba172 bfd81eb2 3ed2ba3a 3f9d45fb 3f459747 3fdfe831 3faa3bb3 bebcf121 bfb18ac4 bf5d572f 3fb6119b 3fd08a80 bfe61703 bde02b76 bf9febe9 3f7090b7 bf3c4982 3f18a66c 3e9e36c0 bfc621d7 bc15c42f bf959582 3fa00ba4 bffb5b51 bfaf0d2f bfe1d0c1 3f1f5279 bfd4ee3d bffa923c bf7e17d9 bf917894 3fd0b58d 3eee08d5 3f8030bb bfe17046 3f80f8b1 3ebd803f bf5f4943 3f3fc97a 3fe4e928 bf906b26 3f825735 bf82407a 3fa183c8 3ff4d04f 3fe4b0cd bff34686 3e812d88 3ffadee2 3fd73a62 bfc67e86 bff6aefa 3fee5f1d bef9d0f8 bfc2394a bf87da7f 3fc2155b bfefea41 bf89aa16 3f6143f6 3ffc420c 3f5c742b bf2b18d9 3ffa8655 3f01221c 3f97f0bd 3f0a29a1 be31c8ad bdb7c63e bfa23a65 3eb7ca8c 3ee43a2c 3f14f441 3f506824
out float32 - : 3c2c2499
case float32/n1000
tol 0
in x float32 1000 : be3f251d 3eff6b15 3fe08606 3fa9dcf3 bfede73e bfedabd3 3f9917d7 bf9da016 3fee7384 bfaf6d8d 3ec13573 3ff420a2 bfe53a7e be82f66b 3fbc8549 3fd295eb bea50694 bfa023c7 bf9e597f 3f8ed60b bff0f650 3fcd67b7 bfb15e2f 3ecf2af6 bee0927e 3f9d39e3 3fd21fa7 3ebda67b 3e725b78 bfc21f8e 3ff7138a 3f1dd316 3db54f31 3f1bd767 bfb101c3 bfbd30ca 3f84fb3a bfc03b15 bf0acbbf be2e4f58 bf80ab3f bedc19ef bed550d6 3f6c63bb be5cac90 3fbe2774 3f197faf 3ee00251 3df03dc4 3f3b7250 bf284bf4 3fa3fa22 3f108db6 3f644b87 3f80c88a 3e094010 3f1cd5a3 bfab65ce bf6863d8 3fa9efa3 3fd277ad bf463294 bfa079ce bfeca774 3faa3ea1 3f8d32a2 bff24f9d bffeeef4 3f93bbf1 3f48959f bd0dc8cc bfb18129 bd11fd0b 3f9151c5 bf91a7fa 3cca8769 3ff24ff0 bdde05d1 bf56405c bf80f400 3e085b84 bfcc0e91 3ef0b4e7 bf83cac2 3ee25ea1 bffec5a0 3f170a5b bff93645 3ffaf79b 3f44f6d2 3fecc437 bf69c0d7 bf312dc2 bdc79d69 3e248732 3f42139b 3dd19bbd bf9e2673 3fdc3a73 3fad27a3 bfc21580 3fc4881b bf8ab365 3f1284ab be378881 3ffa115c 3f5a5080 3f92bfb6 3f5a214d bf0232cf 3f57e469 3fa71f5a bfe3be0a 3f8062b8 bfa77fdd 3f823321 3f5020e3 bfbe4f78 3f712d5c bfb8d568 3f4dded2 bf9e1836 bf5f167a bfd4c9f2 be956285 bee2989d 3fc84dc4 bf03c852 3d191b1f bf8e98df bff95245 3f412e76 3c07e474 bfbfe4dd 3f3d89d8 3f800a8c 3fa265f3 bf485914 bf634c68 3fd7e430 bf78aec5 3fb8a2b2 bf44084e 3fbd23c0 bfaae353 bfad64f7 3fab0bf2 3f88aa1d 3feae1c5 be3d7dfa 3f868ff3 3edee63e bc89d682 bf21278e 3ecafa00 bed55b2a 3ee9ce5b 3bf6cf06 3ff90b6a bf44b932 3f34d9d1 3fee2c84 3f4d279a bf66b5d7 3e6f989e 3fb660f6 3ec2ff3f be122331 3fd274ec 3ef6d589 3e21a13b bf82387c bf621137 3eac8863 3fb80843 3f9bef1c bee89f2f 3f570899 bf903414 bf8a9705 bffb1195 bf3ac3ff beb4d5e7 be608f0e bf8e6ccc 3f900c71 bfc0ca11 bfea7eed bfa72cb9 bea1c683 3f79ba80 3f85163a bd376d2d bf9c1b6a 3f3b99bf be9d50d1 be5fea2d 3f82af0d 3fb68c2a bfc2331b 3fc5be5e 3f8f80c1 3f7d484a 3ffb8fa6 3f917491 3fbf0b98 3eb92be1 3efd63b3 bd81e24f bfa81559 be18efae 3f5f6a1c bfca4f4a 3f8adc3c bf736654 bfbc0c2d bfb9dc92 3f8ef407 3f278033 3f9b223c 3eaaa37e 3ff2f0cd bfd4834c 3cfc889d 3fa62f99 bf891033 3f6c1f9b bf4d1cbc 3dda1391 3efe0d36 bfad57e3 bfa8d538 bfb99edc 3df045fd be3630f4 bfbecaf6 bf065393 bfc32d9a bf5c49ef 3f6d2803 3f0a8d7d 3f8e30e6 3f86e897 3ff21ac1 bffbd903 bde98cbd 3d115de1 bcf9b9ed 3e0a1499 3f869657 bfeb7595 bf43e72f bf9812f1 bfc95ccc 3de66eca bff19cae 3ee2ac51 bd5bbe46 bf8f05b8 bf07cb70 3fcca957 3f84fdc3 3f9bc98b 3faddaed bfce47b8 3f83cd7b 3fa68360 3f53f611 3f8a20aa bfd485e7 3f779200 beec23e4 bffff015 3fe50402 bf023b7e 3e1d94f4 bef0243a 3fac9932 3dc813d2 bddc34c4 3ff3c7d9 bf80b45c 3f4e554d bff5b2a1 bf2ecc74 bf1432a6 3fe2a8ad bf8d6667 bfefbff0 bd99f53d 3ea117b8 bed9e1fc bed17640 bdab9db2 3f672d7d bf1efe96 bf1c65c9 3e34eed1 3e7280c2 bf1137fa bf76f22f 3e92fb44 beae7bbf bef6b57c 3f7a74d8 3fadcf44 bf716910 3fa93036 bf09102a 3f90effa 3f8ccb99 3fc600ba 3fa8929d bf4f1e0c 3f31a4a8 befb837e 3f1cd838 3f34f15f 3f1e676a bffd5939 bfc2e92b bf9dd778 bfbb326a 3f64e3be 3e0179e5 bdc081be bfcf05c4 bfd93dce 3ec40543 bffd821f bfe54837 3ee87086 bf93bbbb 3f8081af 3f7c1d0f bfab5d35 bfa950fc bf924507 bff9e9d6 3fe9a782 3f13f78a 3d5c1cd9 3f79c306 bf3a436c 3c697b1a bfddf767 3fa67821 3f86423d 3fd552d9 3f99cdef bf2f05a5 3eef4bb7 bea2307e 3fdfdbd5 3d9f87a9 3ea6cca5 3fb24c82 bfab82b7 3f86cebf bf60da94 bf823c42 3fc41486 3e55412d bfbb7bea 3f92ed91 3f9cda56 bfbbaa7b 3de689cd bff85762 3fc4cb89 3fb400d7 3ffca3ed bfa0b214 bed95874 bed372e7 bfdc531d bea345af bf1e3308 3eb1b488 bfec51c8 3f8a71ed 3f88715d 3f86773b bfaae3ec 3f4de4fb 3ed20c62 bf933a0e bf4bde9b 3e8e1e78 bf78cf78 bf1ce3b6 bf224174 3ff76934 bf9160b7 bff4229e 3f2fc6a5 3fec388f bf7a3309 3fb9d48a bed5a5cc 3fd94268 bfe2e1c3 bf889d31 3e062587 3ecec49e bfe6d0ca bff1bb0c 3fc8d42c 3faa129a 3fcf2575 3f8efd04 3ecdc8fb bf928288 3f8c33fb 3e6a1aaf be4e7696 3fe77f47 bf403284 be562247 bf60b412 3f7f905e 3ce592cc befbfbd1 bff7293a 3ff122ed 3fc5a963 bfa67856 3e28ccec bfa1eb2a 3fde0d98 3f8effa3 3fa2b2eb be896901 3d6e0b19 bfba8a80 3fc0bf82 bebb46ed 3ecc678b 3dc93080 bfbdad6e bf934cc9 3f857f89 3fe55669 bcb8fdf5 bf4d8092 3f6e78eb 3fa0e38c bfa5c453 3fddd427 be0549c6 bfdeebad bef2545b bf58ee96 bf9be15d 3e296388 bf734fae bfade9c2 bebc4e56 3fc5b6b5 bfe5a0f0 bf8ec840 be7a43e4 bf8bb8dd 3e92d63e 3fba0b49 bed7d9f3 3f293888 bfb578d3 3f8a19f0 3fd8f37f bfc8be6d bfd84f9f bfd33ae7 3f1cd5df 3fd50f48 3f84aa40 bfbc0e5b 3f9784ee 3f7e539a bf7d8045 bf4ecc4a bfdff402 3f2579ad bf0420d4 3e9898c9 3f8a46d0 bf0bcaaf 3f89e04e 3fae621a 3f25c8f4 bfc39665 3e97f653 3f8c87f5 3fb44e86 bfcb8460 bf78ba0d bef4a768 bf19b544 bfe57ffe 3f4ddf86 3fb28cce be2fe03b 3fbea6bd 3fa06fb4 bf3156c7 bf77c867 3f42099b 3ff07d77 3f8ed94b bea55d0d 3fc986e8 3f82aaa0 3d389d20 3ff7f6bd bf922183 bef0b377 3fa934da 3f28fc16 3ffd8c9c 3f55e488 3f037371 3f99b418 bfb36edd 3e80f536 3f405663 3e9d3bda 3f328f7a 3fc27266 3f071003 3f6aeae3 3f16d0eb bf15590c bfdf99d4 bf908f7e 3fc3b072 3f8a3e6b 3fbdfae1 3e9ef33e beb83eb2 3f0fe343 bff8a430 3e7b5d2c bfce48ed bfa2cf5c 3e468761 bf8240f3 bf72829b 3dd7916b 3fc646bb 3fb853b1 3caefd06 bfae3026 bfad6f71 3bed42b3 bfd1093e 3f87a710 3f3e4d3f 3f6c9b91 3f9e5d1d bfffa9e1 3fa213e8 bfc406bf 3fa6e96f bfef6d5c 3f18ad0b bfb34ea8 bff0ab4f 3f5da92c 3f936140 3ff34809 3ff550ef bfcce0b3 3fdedaf9 3fd5f04b 3e73d56d 3f7d3b91 bf2120d1 bfaef9c3 3f91208d 3f9d97e9 bf64dc08 bf0cc30f 3ec33efc bfaf39bf 3fef5128 3fdc88b8 3fac92f9 3edfdde6 3e89bb58 3fc1efac 3fd7a78f 3fc4cbf8 3f4cf9ce 3fa8e6e2 bf94e6ea bfdf30a7 bfd8e253 3ef0a8b0 bfc6d660 3efa8bb2 bf394e38 bec675ef 3e6a2e59 3fd3190d 3f8b069e 3f72bd87 bfa99216 3f584dad be7ee0e9 3fa47d7e bededc33 3f4e14c3 3eefe8e5 3e9a5e6d 3e11ef5c 3eb275a5 3f9d16fc 3fbc4327 3e37973d bfb1ef8e bed94cec bfab45d8 3f1bdf8f 3f2ed890 bfebbdb2 bfb82c3b 3fe5997a 3f115eae bf81264d be921dc9 3d402cb5 3f4edb94 bf362f9a 3fd4acde bffd5f17 3f296d89 beedf51f 3fa1b942 be74da6b bfb5ac39 b9f49398 3dc8beec bfcc3b51 bfd40b08 be603d50 bf714414 3f53716d bf1e2eb5 bf737e30 bd8ef092 3f9def62 bfa31fb6 3f35b4e7 3fe200a6 3f8e1de6 bfe5648c 3fe44478 3fab0196 3f3a4765 3fc78a81 bf3d218d bfe76adf bfbbfc93 bf2d9379 3f39ed2e bfcabfe9 3fb3863e bf9ab4f7 3f88a0d2 bef324f7 bfeeb1fe 3e61697a bff91a3e 3f6c2835 3fa3c25a 3d3286d8 bf58edd2 3f8fde2f 3ecc6012 bf90bf61 bfe9b8e8 bfd6a753 bffa2faf bfb47504 3eee98d1 3fc9c9ba 3f00cbc8 3f0504d6 3ffa8c6d bed05764 bf9782fa be084ce3 3ff21feb bed58af6 bfdc9bd5 3f0451ff bffe7b34 3f839266 bfe4e387 bf658f0e 3fcf8532 3f0e7861 3f88408f bf751f44 3fa538be 3f89d386 bf9130fa bddeeef1 bf66f666 3fa022b5 3fb5a03b bdbc873c bfa52c93 3fa586d4 bcaa877e bf388bb7 3fcca3ef be111718 3fd92566 3fb1b69b 3f06ba88 bf2d9faa bf812dfd 3f6ddeec 3e8dc48c 3f419ac0 3faec747 3f86dd6b 3fd7894b 3ef86a63 3fa378f5 3f651cf6 bff0fb3c be95817b 3f384675 3fba3c10 3f1622d8 3fb34ce1 bfdc9a73 3fd0c7ca 3fd7810c 3fa6f79a bfeb6f4e 3f8e15a8 3f1b5ca5 3fe5f4a4 beca4d45 bf83d14f bf64a683 bff05022 3ffecb87 3e7cb927 bf6cae65 bf095c94 3fdaebbb 3bc4c619 bbfe977d 3f79eccb bfd45ab6 3eef1e45 3fdb9e8d bf0def35 bebd5d9d 3ee6ffbd bfd0dcc2 bf0490cd 3e50feec 3f44f716 bfc47455 be678466 bfdbb841 3e55515d 3f241f81 3eb5882e bf822ac8 3ea3e497 bfa224b7 bfde1f7a bf5a81fd bf613c3d 3f5e5d9e bf3bc9ba 3f914143 3fa5a63e bf8f504b bef1e5e6 bf25f707 3f66e262 bf490567 3e93ccac 3eab3ebd 3fb494af becc432c 3fda35f4 bfad3bf6 bf80c521 3fc3f78f bd92bf03 bfe73ed7 beeaabda 3fa1becd 3e126272 bf8156cd 3ffed1f1 3fab2980 bfd64a19 3d1a6db1 3fb90ccf 3fcefc96 bfd4417e bfae2ed2 bf310a9e 3fb12e0a becb4618 bf814e72 3fe84666 bfb12f92 bf702253 3fa125b1 3f30c7cd 3cae0f3e be1d6aec 3fcada32 bfe43b56 bf509b2c 3fdb4cc4 3feeba83 bdf0607d 3fa23d15 3e0463dd 3f8636b5 3f806353 3f0a0095 3f2f3e13 3f6a5154 3e3010fb bfce39dc be9a681c 3e0a3847 3dea9eb8 3ff664ab bfeeb8e9 bfc40a6f be50a701 3faa1992 be3b824c be943cc1 3f1b47d4 3fc2b4a5 3d230370 bf1aab64 3fa330cd 3fb9b4f8 bf3704cb 3fd97bc8 bf590976 bfb82e4f 3f7d0244 3fd1e2a5 bfc0fdc5 3e33576a bf026382 bfd2435b bee261e4 3e86afb8 bf6831ef 3f806b04 3e759eca bf13db74 3cea1e22 3f1c0fc7 3f166443 bfd42306 3ea1e899 3fa7dfc0 3f0df6f2 bf3124c6 3f9c2ad5 3f42bccb 3f8b7118 bf14fe34 3dea8e37 bfb24688 3f1ed67a be633254 3ee18b59 3f80142a 3e0657aa bf91c7a9 3ddc7fcc bf874fc2 3ffa6a8d 3f84bb51 bfbab798 bf8bb398 bda66a28 3f9cb028 3fd882e0 bf64d568 3e1701a5 3f0e71f0 3f617965 3f856a35 3f4c8665 3e7a0fcb bfb7a7b6 bd00d7fa 3fb90a92 bee99745 3f467818 3fdb0dd2 bf89902c 3fa03334 bea3a439 3d875953 bfd6f86e 3fb1ab63 bfd32a60 bf219266 bcbe8751 3eebbdce 3e89d98f 3fe97de9 bfe004af be677beb 3f4d1990 bf68491f bfc8f53b 3ff2477a 3f8092db bf68a16e bf0b6adc 3ce4d1e0 bee68ead bf7b63e1 bf626b79 3fc878b0 bf9bd91f bddf59ac 3f797569 bfe53fe3 3f4c03ac 3f8c3cd9 3cef5670 3fcffd5d 3ed44098 3f7103f0 bf2ed23d bf008814 3fda8f4f 3fe407d9 3e0edbb1 3fe98923 bfac46a9 3f1c2ddf bf9130c9 3fc5b960 3fb7b2c0 3f22f2e4 3f73b68e 3fbae6ef 3f4c3171 bf965bd0 befe44f9 bf54cbf3 3ffe76a2 bd9f37bc bee120b8 bedf641b bff117c4 bedfea31 3fd3ecec bef46d19 bff18a39 3d79bd81 be952436 3fdbb276 bf7bab59 bfbbc2cc bef41e19 bfad5b17 3fef939b 3fc0c955 bf93ef40 bfb58177 bf89a717 bf63d133 3f1665ab 3fd0949f 3faa2525 bf1e19d4 3f3fa1b9 3f8b6105 bfcdf560 3fa558f7 3f93a923 bf61b8a8 3f9a04be 3e6b3129 bfe5c5c7
out float32 - : 3d702ddb
case float32/special
tol 0
in x float32 14 : 40200000 80000000 00000000 7fc00000 bfc00000 7f800000 40200000 ff800000 00000000 80000000 7fc00000 3a83126f bfc00000 40e00000
out float32 - : 7fc00000
case float32/zeros
tol 0
in x float32 10 : 40200000 80000000 00000000 bfc00000 40200000 00000000 80000000 3a83126f bfc00000 40e00000
out float32 - : 3f666cf3
case float32/minus-zeros
tol 0
in x float32 2 : 80000000 80000000
out float32 - : 00000000
case float32/zeros-both
tol 0
in x float32 5 : 00000000 80000000 00000000 80000000 80000000
out float32 - : 00000000
case float32/3x4-all
tol 0
in x float32 3,4 : 3f5d776f 3d9a464a 3f6f6184 bf822eae bff209a3 be9b9cb1 3f16e9ff 3fcc677c bff91bdf 3fad6273 bf89f49a bfa11df9
arg axis none
out float32 - : be315418
case float32/3x4-axis0
tol 0
in x float32 3,4 : 3f5d776f 3d9a464a 3f6f6184 bf822eae bff209a3 be9b9cb1 3f16e9ff 3fcc677c bff91bdf 3fad6273 bf89f49a bfa11df9
arg axis int 0
out float32 4 : bf7d9bdd 3ec02a39 3e188315 be67b873
case float32/3x4-axis1
tol 0
in x float32 3,4 : 3f5d776f 3d9a464a 3f6f6184 bf822eae bff209a3 be9b9cb1 3f16e9ff 3fcc677c bff91bdf 3fad6273 bf89f49a bfa11df9
arg axis int 1
out float32 3 : 3e5bc460 bb0a2a00 bf3b6600
case float32/3x4-axis-1
tol 0
in x float32 3,4 : 3f5d776f 3d9a464a 3f6f6184 bf822eae bff209a3 be9b9cb1 3f16e9ff 3fcc677c bff91bdf 3fad6273 bf89f49a bfa11df9
arg axis int -1
out float32 3 : 3e5bc460 bb0a2a00 bf3b6600
case float32/3x4-axis-2
tol 0
in x float32 3,4 : 3f5d776f 3d9a464a 3f6f6184 bf822eae bff209a3 be9b9cb1 3f16e9ff 3fcc677c bff91bdf 3fad6273 bf89f49a bfa11df9
arg axis int -2
out float32 4 : bf7d9bdd 3ec02a39 3e188315 be67b873
case float32/3x4-axes0+1
tol 0
in x float32 3,4 : 3f5d776f 3d9a464a 3f6f6184 bf822eae bff209a3 be9b9cb1 3f16e9ff 3fcc677c bff91bdf 3fad6273 bf89f49a bfa11df9
arg axis ints 0,1
out float32 - : be315418
case float32/3x4-axes1+0
tol 0
in x float32 3,4 : 3f5d776f 3d9a464a 3f6f6184 bf822eae bff209a3 be9b9cb1 3f16e9ff 3fcc677c bff91bdf 3fad6273 bf89f49a bfa11df9
arg axis ints 1,0
out float32 - : be315418
case float32/2x3x4-all
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis none
out float32 - : be471209
case float32/2x3x4-axis0
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis int 0
out float32 3,4 : bf0a6189 bd9bc728 3e455d1c bf61ad1a bf03af3b be5648f8 3eb47812 3ec42877 bf210ad8 3f896fff bea1b765 bf95870c
case float32/2x3x4-axis1
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis int 1
out float32 2,4 : bfa74eb3 3ec9b3b5 3f0aff94 bf4e8a2d 3e3cd6a0 3e06d031 bec7b501 be9bca44
case float32/2x3x4-axis2
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis int 2
out float32 2,3 : bee34e86 bf164320 3e17bf1d be55c378 3f17ca86 bf2afa1a
case float32/2x3x4-axes0+2
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis ints 0,2
out float32 3 : bea71821 3b43b300 be850a53
case float32/2x3x4-axes1+2
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis ints 1,2
out float32 2 : be96a711 bdc1abdc
case float32/2x3x4-axes0+1
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis ints 0,1
out float32 4 : bf0fb3df 3e868de7 3d9c944d bf0e37a8
case float32/2x3x4-axes0+1+2
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis ints 0,1,2
out float32 - : be471209
case float32/2x3x4-axes
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis ints -
out float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
case float32/2x3x4-axis1-keepdims
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis int 1
arg keepdims bool 1
out float32 2,1,4 : bfa74eb3 3ec9b3b5 3f0aff94 bf4e8a2d 3e3cd6a0 3e06d031 bec7b501 be9bca44
case float32/2x3x4-all-keepdims
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg keepdims bool 1
out float32 1,1,1 : be471209
case float32/2x3x4-axes-keepdims
tol 0
in x float32 2,3,4 : bf96d078 3fa55a73 be8eadde bfce2d09 bf87722f bfefadab 3f8441c6 bee6a0ae bfd7a971 3fe19a00 3f5fd21f beb7e840 3dc6eeeb bfb8d358 3f2a057d be1c008a 3cf0bd13 3fba1b6d bea816f5 3f9bbc67 3eda7a63 3ec517f6 bfc0c4c2 bffd1409
arg axis ints 0,2
arg keepdims bool 1
out float32 1,3,1 : bea71821 3b43b300 be850a53
case float32/3x1-all
tol 0
in x float32 3,1 : bfc1de8d 3e79b60d 3f9c13a8
arg axis none
out float32 - : bc8c5840
case float32/3x1-axis0
tol 0
in x float32 3,1 : bfc1de8d 3e79b60d 3f9c13a8
arg axis int 0
out float32 1 : bc8c5840
case float32/3x1-axis1
tol 0
in x float32 3,1 : bfc1de8d 3e79b60d 3f9c13a8
arg axis int 1
out float32 3 : bfc1de8d 3e79b60d 3f9c13a8
case float32/2x0x3-all
tol 0
in x float32 2,0,3 :
arg axis none
out float32 - : ffc00000
case float32/2x0x3-axis0
tol 0
in x float32 2,0,3 :
arg axis int 0
out float32 0,3 :
case float32/2x0x3-axis1
tol 0
in x float32 2,0,3 :
arg axis int 1
out float32 2,3 : ffc00000 ffc00000 ffc00000 ffc00000 ffc00000 ffc00000
case float32/2x0x3-axis2
tol 0
in x float32 2,0,3 :
arg axis int 2
out float32 2,0 :
case float32/2x0x3-axis1-keepdims
tol 0
in x float32 2,0,3 :
arg axis int 1
arg keepdims bool 1
out float32 2,1,3 : ffc00000 ffc00000 ffc00000 ffc00000 ffc00000 ffc00000
case float32/2x0x3-all-keepdims
tol 0
in x float32 2,0,3 :
arg keepdims bool 1
out float32 1,1,1 : ffc00000
case float32/2x0x3-axes-keepdims
tol 0
in x float32 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out float32 1,0,1 :
case float32/scalar-all
tol 0
in x float32 - : 3e1b7856
arg axis none
out float32 - : 3e1b7856
case float32/3x9x20-whole-all
tol 0
in x float32 3,9,20 : 3f33a466 bf9c250f bf5b2038 be455e19 3f7cc825 3e8605c4 3f4dea53 3fa4c195 bfb1011a 3f781277 bfda98c9 3f62d332 bf1f0b77 bfa34951 3fd560b5 3f20c3fd bfe46e18 bfbd6496 bfe6d768 bfdea47f bf7decb3 be05f53f bf5aa718 3fc0e7c9 3fa6d9df 3db513dd 3e088e56 bff067c9 3e53b122 3d9c6cd4 bf5c8a1a 3f68cde6 bf73bcda be221197 3faace74 bfd9381b 3f97f394 3f648d62 bfb3f8f9 bfa3df46 bd71c343 3fa7b312 bf08574e bfc5412d bf8bd78f 3d4da761 3fe07dcc bf83cb90 bfbdbbbc 3f6dffda bd1f893a bf095acb 3c0ba134 3f43b8a8 bf98049e beee27f6 bf103015 3fe2d5bb 3f049812 3fa1a3a6 bffabec4 3e2d55a4 3f44737c 3ecc971f 3eaa8d67 bd4112f0 3e275f51 bf8b15ba 3f0d0459 bfe1e085 3ee9582a bff239a2 bfbc8f65 3f5173e1 bfded343 bff511f3 bfb04d67 bf1925d9 3f5a70ef 3fdec8d7 bffb9650 bfa79852 bf9f19d4 bece6c41 3f6f23d6 bebfd5d8 bfbd662b 3d7e9f06 bfbc84d0 bfb15f51 be4960c0 3fcb6b17 3fbe031d 3fc356a0 bf4ba854 bfbf6bbf 3e48564b bf8d0658 3ff838d1 bf162ce9 bfca7d3f bffd3aa3 bed21ed7 3fcdda39 bf257bf1 bfe80540 bfc41581 3f3c8152 bf6dc22f bf546e62 3f7d770c bec1ae3a 3f111051 3f31b2e4 bff19ae8 3fd2bf9e bf3e419f 3eee538b 3fd46951 3fe7ccbe bcba8fc4 3ecc0de5 bed2230a 3f01e16d 3fb6eb07 bdcc6375 3f58d469 3f642246 3ff45c3a bfcd6989 3fac03f9 3f1fde7a bfcdc0a7 3facfaa5 3f3a6bb7 bfa9019a bff468f4 be864659 bfb196e1 bf1839a4 3e91a244 bfd2db90 3fe3c2dc bfa687df bf7aeeac bfa63692 3fb8bc2e bed40ad1 3fe8fc72 bf9a5a6d bff79181 3fd769d4 bf6c2e21 bef22636 be79be19 3f63ab07 3fac3080 3ea79eb3 3ff2cb1c bea5bf89 3fbceb83 be8b87c5 3f8ffb6b 3fd92edc 3fc9467d 3f10435b becf99ba 3e2cefb7 bf0e8700 be9242e7 3ef05c5f 3ef6c8fe 3ebe2375 3e86e603 bed7fc44 3ec83e7d 3ccbcd3d 3fd593ef bfe8fe99 bec57fdb bf8bf152 3f865f7e 3f771053 bea02613 bf9689c1 3ef63cfb 3f4b61e1 3ea6224a 3ff9506b bffee30b bfc3e5e8 3fd10f92 3faeadb6 3f81210b 3f8a4dcc bfb7e2cd bf420303 bf6bb258 3f1df7a8 bfea1dc1 be8d117d bf973e79 3e276bd6 3fd9afff bed74920 3fa2c2f3 3f8ea4da 3f93ae85 bceabd27 bf8de62a bf31028c 3fad0797 3fb88193 bf6e061e bf3c060d bfd6ec95 3f584c83 bd44f457 bfa8310b 3fba6be9 3f552ded bfb249f5 bf7a2220 3fdcc256 bf91f657 3ea23a56 bfc6f2e7 3ff74566 3e95480c bfe8d214 bf6b8ad3 3fd91388 bfc62cb2 3fbc7ab5 3fafafe5 3ff48f97 3f8f802e bf961020 bfb2d3d0 3f0ea271 bf88b671 3f442f4b bfa611e9 bca1b789 bf7b784d bfaf21ad 3d9e0f1e bf82f4ff 3ff88d1f 3fe0d471 bf42b04e 3f48b19e 3fad8f69 bdc92b19 3ccb3b0b 3fb2e6e1 3f846759 bf816e20 3f5a725c 3f9ec501 3f91842e bf01025d bfa99d57 bfca47f4 bfa65abd bf33e226 3fd783de bf7cc3cb bf0f075c bff872b8 be8375a6 bf06db0c 3f8fb409 bf997dee 3f12b7e7 3f9a6d90 bfd8fb34 bfa250bc 3fbb104f bf8ee80a bf9cb8ad 3ff01b61 bfd761b1 3f28c474 3f6ea68f bf8e88a6 beda9914 3fe487ea 3bb4ab70 3f28dcf5 bfacfeed 3e902428 be983667 bc2a19e7 3fa3db6a 3f80ccca bf4fcb57 beea4243 bf897596 3fc2c68a 3fb1250d 3f076544 3fbccded bfc7b839 bfa725f2 bfc8fb84 3fe553d2 bef869d7 bff334a7 bfcf8e9f bf60fb17 3defe366 bfbac8d7 bd4d9769 3deeb3c3 bfbdc411 bfa06b99 bfc1daf0 3fb2ffe7 be6d8419 bf3edce8 3ee922da be4825e5 bfb518cd 3fdcc77d 3f89d1bb bf8d401b bf63221f 3e8bbafc bfa6c10f 3ffe9528 bfb0b8af bf818881 3f551b39 bfd02ec8 3f0d453d 3e8c5b22 be053f30 3fd43ad6 bfe2db9e 3f663956 bf2a4633 bf8d00f3 3eddbca4 bfd1745c bea1b675 3fbebc28 bfc224e4 3fc26f39 3fd6d156 bd10bb5d bfc2cf31 3dfdcf9f 3f3b1eee bfea10f5 be3820d6 bff2b539 befe54bb bfd402da bfca6667 3d802f73 3fcd6c14 3f043146 be99835a bfb5c04c bfd088fd bef77e9e 3f4849d6 3f3dd236 3ff7e58b 3f166af0 3fe154c0 3fddf30c 3eaa6514 bf906a4e 3f3e2756 bfcd7154 3e3b0795 bf5233a9 3e5f640e 3f174125 bf0d00b4 3f7ffb59 3ff47004 bf91a325 3f49f834 3fabeba9 3f83b9fb 3f1138bc bc93a1b1 bf5eff3b bf636c61 3faae92e be9baddb bf289bcd 3e381a34 3f77c641 3f53d46f bff230b3 3f4618b2 3e460c7c 3f25ebd4 bfe16703 3fd1a53a 3f1552e1 3fb32855 bf0f1ab2 be978dc1 bed53ccc bfbac03d 3f77a9d1 3f6721a3 3fd4ad29 3fa8f05f beb64292 3f9f3d6c 3f5402af bff5b4aa 3fca8248 bfee5076 bfec4ea3 bf8ec85e 3d8c6506 bfacc485 bff773e9 bfd35e08 3f111928 bff187a9 bfc58898 3f653ae5 bfad0468 bf95653d bff9bc1f beb814a9 bfa23ed8 be801cd8 3f240a41 bf8e7dab 3f9552e6 3e847c0d becd43d3 3ffecd0d be988b34 3f23a466 3fd494c7 3f9fe410 bf6da3e2 bdd736a5 3f825809 bfaa17cd bf59a3c6 bfe71030 3f689686 3fefd39a 3febabfb bfe21379 bec8ed1e be18ee80 3f818fef 3fad1a0a 3f828734 3fe97c94 bfa50306 3fdb6970 3efce71f 3f98172d 3faaab49 3f7cf168 bf7c1589 3f593f7f bf16302b 3eea10fc 3e339532 3ee59cdc 3f86b5ee 3effe338 bf5df57c 3fd22133 bf51ae76 3fc61526 3fa6c201 bff749f4 bf2b49a3 3f9954fb bff533a5 be41b0bc 3fde9511 3fa90604 bed2d55c bd9b01c5 bf85fc72 beda75f8 bf3f01db bfeec3d5 bf9feaa0 bf8b71d4 3fe623bb 3f35e84e bfeffa38 3eba3326 3e9c94cb 3e98b7f5 bfcd24d1 bf7be354 bfde29e1 3f4c9933 3f0a44e6 3f95200c 3f8a0a5a bf4410f5 bfc57572 bf44980e be07a0d5 bed1eb2d bfb4c0cf 3ff8f9eb 3f4e0583 3f210d46 3ff2d2aa bf2e80bd 3ed77b7e bff05111 3fd66edd be908bde bdd1fe10 be9190c2 bf6877fa bf969a8f 3f96698d 3fdd53bb 3fafb646 bff655ba bfd353cc bf16bebc 3f64e45e 3ebb67a8 3fb73afd bfdba224 3fd5a602 3fd8b3c2
arg view str whole
arg axis none
out float32 - : bd3a01f9
case float32/3x9x20-whole-axis0
tol 0
in x float32 3,9,20 : 3f33a466 bf9c250f bf5b2038 be455e19 3f7cc825 3e8605c4 3f4dea53 3fa4c195 bfb1011a 3f781277 bfda98c9 3f62d332 bf1f0b77 bfa34951 3fd560b5 3f20c3fd bfe46e18 bfbd6496 bfe6d768 bfdea47f bf7decb3 be05f53f bf5aa718 3fc0e7c9 3fa6d9df 3db513dd 3e088e56 bff067c9 3e53b122 3d9c6cd4 bf5c8a1a 3f68cde6 bf73bcda be221197 3faace74 bfd9381b 3f97f394 3f648d62 bfb3f8f9 bfa3df46 bd71c343 3fa7b312 bf08574e bfc5412d bf8bd78f 3d4da761 3fe07dcc bf83cb90 bfbdbbbc 3f6dffda bd1f893a bf095acb 3c0ba134 3f43b8a8 bf98049e beee27f6 bf103015 3fe2d5bb 3f049812 3fa1a3a6 bffabec4 3e2d55a4 3f44737c 3ecc971f 3eaa8d67 bd4112f0 3e275f51 bf8b15ba 3f0d0459 bfe1e085 3ee9582a bff239a2 bfbc8f65 3f5173e1 bfded343 bff511f3 bfb04d67 bf1925d9 3f5a70ef 3fdec8d7 bffb9650 bfa79852 bf9f19d4 bece6c41 3f6f23d6 bebfd5d8 bfbd662b 3d7e9f06 bfbc84d0 bfb15f51 be4960c0 3fcb6b17 3fbe031d 3fc356a0 bf4ba854 bfbf6bbf 3e48564b bf8d0658 3ff838d1 bf162ce9 bfca7d3f bffd3aa3 bed21ed7 3fcdda39 bf257bf1 bfe80540 bfc41581 3f3c8152 bf6dc22f bf546e62 3f7d770c bec1ae3a 3f111051 3f31b2e4 bff19ae8 3fd2bf9e bf3e419f 3eee538b 3fd46951 3fe7ccbe bcba8fc4 3ecc0de5 bed2230a 3f01e16d 3fb6eb07 bdcc6375 3f58d469 3f642246 3ff45c3a bfcd6989 3fac03f9 3f1fde7a bfcdc0a7 3facfaa5 3f3a6bb7 bfa9019a bff468f4 be864659 bfb196e1 bf1839a4 3e91a244 bfd2db90 3fe3c2dc bfa687df bf7aeeac bfa63692 3fb8bc2e bed40ad1 3fe8fc72 bf9a5a6d bff79181 3fd769d4 bf6c2e21 bef22636 be79be19 3f63ab07 3fac3080 3ea79eb3 3ff2cb1c bea5bf89 3fbceb83 be8b87c5 3f8ffb6b 3fd92edc 3fc9467d 3f10435b becf99ba 3e2cefb7 bf0e8700 be9242e7 3ef05c5f 3ef6c8fe 3ebe2375 3e86e603 bed7fc44 3ec83e7d 3ccbcd3d 3fd593ef bfe8fe99 bec57fdb bf8bf152 3f865f7e 3f771053 bea02613 bf9689c1 3ef63cfb 3f4b61e1 3ea6224a 3ff9506b bffee30b bfc3e5e8 3fd10f92 3faeadb6 3f81210b 3f8a4dcc bfb7e2cd bf420303 bf6bb258 3f1df7a8 bfea1dc1 be8d117d bf973e79 3e276bd6 3fd9afff bed74920 3fa2c2f3 3f8ea4da 3f93ae85 bceabd27 bf8de62a bf31028c 3fad0797 3fb88193 bf6e061e bf3c060d bfd6ec95 3f584c83 bd44f457 bfa8310b 3fba6be9 3f552ded bfb249f5 bf7a2220 3fdcc256 bf91f657 3ea23a56 bfc6f2e7 3ff74566 3e95480c bfe8d214 bf6b8ad3 3fd91388 bfc62cb2 3fbc7ab5 3fafafe5 3ff48f97 3f8f802e bf961020 bfb2d3d0 3f0ea271 bf88b671 3f442f4b bfa611e9 bca1b789 bf7b784d bfaf21ad 3d9e0f1e bf82f4ff 3ff88d1f 3fe0d471 bf42b04e 3f48b19e 3fad8f69 bdc92b19 3ccb3b0b 3fb2e6e1 3f846759 bf816e20 3f5a725c 3f9ec501 3f91842e bf01025d bfa99d57 bfca47f4 bfa65abd bf33e226 3fd783de bf7cc3cb bf0f075c bff872b8 be8375a6 bf06db0c 3f8fb409 bf997dee 3f12b7e7 3f9a6d90 bfd8fb34 bfa250bc 3fbb104f bf8ee80a bf9cb8ad 3ff01b61 bfd761b1 3f28c474 3f6ea68f bf8e88a6 beda9914 3fe487ea 3bb4ab70 3f28dcf5 bfacfeed 3e902428 be983667 bc2a19e7 3fa3db6a 3f80ccca bf4fcb57 beea4243 bf897596 3fc2c68a 3fb1250d 3f076544 3fbccded bfc7b839 bfa725f2 bfc8fb84 3fe553d2 bef869d7 bff334a7 bfcf8e9f bf60fb17 3defe366 bfbac8d7 bd4d9769 3deeb3c3 bfbdc411 bfa06b99 bfc1daf0 3fb2ffe7 be6d8419 bf3edce8 3ee922da be4825e5 bfb518cd 3fdcc77d 3f89d1bb bf8d401b bf63221f 3e8bbafc bfa6c10f 3ffe9528 bfb0b8af bf818881 3f551b39 bfd02ec8 3f0d453d 3e8c5b22 be053f30 3fd43ad6 bfe2db9e 3f663956 bf2a4633 bf8d00f3 3eddbca4 bfd1745c bea1b675 3fbebc28 bfc224e4 3fc26f39 3fd6d156 bd10bb5d bfc2cf31 3dfdcf9f 3f3b1eee bfea10f5 be3820d6 bff2b539 befe54bb bfd402da bfca6667 3d802f73 3fcd6c14 3f043146 be99835a bfb5c04c bfd088fd bef77e9e 3f4849d6 3f3dd236 3ff7e58b 3f166af0 3fe154c0 3fddf30c 3eaa6514 bf906a4e 3f3e2756 bfcd7154 3e3b0795 bf5233a9 3e5f640e 3f174125 bf0d00b4 3f7ffb59 3ff47004 bf91a325 3f49f834 3fabeba9 3f83b9fb 3f1138bc bc93a1b1 bf5eff3b bf636c61 3faae92e be9baddb bf289bcd 3e381a34 3f77c641 3f53d46f bff230b3 3f4618b2 3e460c7c 3f25ebd4 bfe16703 3fd1a53a 3f1552e1 3fb32855 bf0f1ab2 be978dc1 bed53ccc bfbac03d 3f77a9d1 3f6721a3 3fd4ad29 3fa8f05f beb64292 3f9f3d6c 3f5402af bff5b4aa 3fca8248 bfee5076 bfec4ea3 bf8ec85e 3d8c6506 bfacc485 bff773e9 bfd35e08 3f111928 bff187a9 bfc58898 3f653ae5 bfad0468 bf95653d bff9bc1f beb814a9 bfa23ed8 be801cd8 3f240a41 bf8e7dab 3f9552e6 3e847c0d becd43d3 3ffecd0d be988b34 3f23a466 3fd494c7 3f9fe410 bf6da3e2 bdd736a5 3f825809 bfaa17cd bf59a3c6 bfe71030 3f689686 3fefd39a 3febabfb bfe21379 bec8ed1e be18ee80 3f818fef 3fad1a0a 3f828734 3fe97c94 bfa50306 3fdb6970 3efce71f 3f98172d 3faaab49 3f7cf168 bf7c1589 3f593f7f bf16302b 3eea10fc 3e339532 3ee59cdc 3f86b5ee 3effe338 bf5df57c 3fd22133 bf51ae76 3fc61526 3fa6c201 bff749f4 bf2b49a3 3f9954fb bff533a5 be41b0bc 3fde9511 3fa90604 bed2d55c bd9b01c5 bf85fc72 beda75f8 bf3f01db bfeec3d5 bf9feaa0 bf8b71d4 3fe623bb 3f35e84e bfeffa38 3eba3326 3e9c94cb 3e98b7f5 bfcd24d1 bf7be354 bfde29e1 3f4c9933 3f0a44e6 3f95200c 3f8a0a5a bf4410f5 bfc57572 bf44980e be07a0d5 bed1eb2d bfb4c0cf 3ff8f9eb 3f4e0583 3f210d46 3ff2d2aa bf2e80bd 3ed77b7e bff05111 3fd66edd be908bde bdd1fe10 be9190c2 bf6877fa bf969a8f 3f96698d 3fdd53bb 3fafb646 bff655ba bfd353cc bf16bebc 3f64e45e 3ebb67a8 3fb73afd bfdba224 3fd5a602 3fd8b3c2
arg view str whole
arg axis int 0
out float32 9,20 : bde09629 3ef4de04 3e5581d7 be8972d3 bf0943fc be974b11 3ebe5ded 3f4c4a0d 3edef5e5 3e9c0fa4 bf6230d0 3fb699f9 3f536759 3cb41540 3f0a2d77 bcb3c2f5 bfb0f5a5 bf3d3de0 bf2b4e45 bf8ef1ea be66f067 bf1efe52 3dd32893 3fda57ef bdade84b 3f376033 3f5d16df 3dd003d0 3e7e6979 beb33d30 bf4ed94b 3eea4b23 3f1bb2e3 beed964c bca034c0 bf886079 3f7ffdf9 3f0eb0d9 bfc4c8e8 3ea22150 3ea50de5 3e40fd68 bf8b8be9 3f1b6eed bf0cc2f9 3f16c2c4 bdf5626b 3e4ee665 bf0925f3 bf486198 3b3778ab 3f2ff9f8 3d265260 3f97c278 bd698e90 3f658204 3eec8ca4 bee13ebf 3e6ff158 bc649955 bfcfebf3 bd759580 be1d84f1 bea5877a bf5c5dcf bf82d819 3e89cc95 bfaa8620 3ea208f0 3e976c7e bf0d59ad bf422eb5 bf307d68 3df60b19 bf7e98cb be82edb5 3dcb5063 bf68547b 3f752db3 3f8a399f bed1d974 3d7225e0 bf749150 bee56bc1 3edd0ff1 3d6a904b be7735fb beafd5cb beaceb47 bfc6a347 bede79db be7d86fd 3f9600cd 3f3bc833 3f0a2283 bf2f611b bf217277 bf56f898 3fbc485b bdef6d15 bf18747b 3f12e8e1 bf904ecf 3fa9e1f7 3e85141f bf144f26 be55814d 3f95c06d bf22cf75 3e6792c3 bea1cf51 3df60938 3e17cde3 3ec13b47 3e17e680 3f8681bd bf4eab7b 3f0cc3ae bd9f6800 3fd03825 3f635335 beab6fcc 3e0700ec 3d45e50b bf18f460 bf1ea537 3fbac65d 3f135321 be097a0b bf8ce2c1 be46900c 3dd6ffc8 bfa2ae24 be408fc8 be0a196c bfa61280 bee8ebc1 beb5f5d4 bf1f0b77 be1e0174 bd540758 be98867c bbcce600 bf9ddb72 bea9224d 3e4514b1 3e9628b3 bd3a27ab 3f8751d9 bf8bb6a7 befded0f be1ef25b bf306273 bc89e505 bf8c0d1e 3f907b59 3f4edc07 3e8d088d 3fe89d89 bf6d07e9 3f6e9a09 bf703968 3f10f0e3 3f1da75d bd633d55 bc480560 3d71128b bf576ba8 3f366384 3f853173 3f1a2fad bf7cf71d bec53d47 3e0a6ef0 bee77d1f 3e450e7c be161d68 be39b3b5 bf1a3cf7 bdbb0deb
case float32/3x9x20-whole-axis2
tol 0
in x float32 3,9,20 : 3f33a466 bf9c250f bf5b2038 be455e19 3f7cc825 3e8605c4 3f4dea53 3fa4c195 bfb1011a 3f781277 bfda98c9 3f62d332 bf1f0b77 bfa34951 3fd560b5 3f20c3fd bfe46e18 bfbd6496 bfe6d768 bfdea47f bf7decb3 be05f53f bf5aa718 3fc0e7c9 3fa6d9df 3db513dd 3e088e56 bff067c9 3e53b122 3d9c6cd4 bf5c8a1a 3f68cde6 bf73bcda be221197 3faace74 bfd9381b 3f97f394 3f648d62 bfb3f8f9 bfa3df46 bd71c343 3fa7b312 bf08574e bfc5412d bf8bd78f 3d4da761 3fe07dcc bf83cb90 bfbdbbbc 3f6dffda bd1f893a bf095acb 3c0ba134 3f43b8a8 bf98049e beee27f6 bf103015 3fe2d5bb 3f049812 3fa1a3a6 bffabec4 3e2d55a4 3f44737c 3ecc971f 3eaa8d67 bd4112f0 3e275f51 bf8b15ba 3f0d0459 bfe1e085 3ee9582a bff239a2 bfbc8f65 3f5173e1 bfded343 bff511f3 bfb04d67 bf1925d9 3f5a70ef 3fdec8d7 bffb9650 bfa79852 bf9f19d4 bece6c41 3f6f23d6 bebfd5d8 bfbd662b 3d7e9f06 bfbc84d0 bfb15f51 be4960c0 3fcb6b17 3fbe031d 3fc356a0 bf4ba854 bfbf6bbf 3e48564b bf8d0658 3ff838d1 bf162ce9 bfca7d3f bffd3aa3 bed21ed7 3fcdda39 bf257bf1 bfe80540 bfc41581 3f3c8152 bf6dc22f bf546e62 3f7d770c bec1ae3a 3f111051 3f31b2e4 bff19ae8 3fd2bf9e bf3e419f 3eee538b 3fd46951 3fe7ccbe bcba8fc4 3ecc0de5 bed2230a 3f01e16d 3fb6eb07 bdcc6375 3f58d469 3f642246 3ff45c3a bfcd6989 3fac03f9 3f1fde7a bfcdc0a7 3facfaa5 3f3a6bb7 bfa9019a bff468f4 be864659 bfb196e1 bf1839a4 3e91a244 bfd2db90 3fe3c2dc bfa687df bf7aeeac bfa63692 3fb8bc2e bed40ad1 3fe8fc72 bf9a5a6d bff79181 3fd769d4 bf6c2e21 bef22636 be79be19 3f63ab07 3fac3080 3ea79eb3 3ff2cb1c bea5bf89 3fbceb83 be8b87c5 3f8ffb6b 3fd92edc 3fc9467d 3f10435b becf99ba 3e2cefb7 bf0e8700 be9242e7 3ef05c5f 3ef6c8fe 3ebe2375 3e86e603 bed7fc44 3ec83e7d 3ccbcd3d 3fd593ef bfe8fe99 bec57fdb bf8bf152 3f865f7e 3f771053 bea02613 bf9689c1 3ef63cfb 3f4b61e1 3ea6224a 3ff9506b bffee30b bfc3e5e8 3fd10f92 3faeadb6 3f81210b 3f8a4dcc bfb7e2cd bf420303 bf6bb258 3f1df7a8 bfea1dc1 be8d117d bf973e79 3e276bd6 3fd9afff bed74920 3fa2c2f3 3f8ea4da 3f93ae85 bceabd27 bf8de62a bf31028c 3fad0797 3fb88193 bf6e061e bf3c060d bfd6ec95 3f584c83 bd44f457 bfa8310b 3fba6be9 3f552ded bfb249f5 bf7a2220 3fdcc256 bf91f657 3ea23a56 bfc6f2e7 3ff74566 3e95480c bfe8d214 bf6b8ad3 3fd91388 bfc62cb2 3fbc7ab5 3fafafe5 3ff48f97 3f8f802e bf961020 bfb2d3d0 3f0ea271 bf88b671 3f442f4b bfa611e9 bca1b789 bf7b784d bfaf21ad 3d9e0f1e bf82f4ff 3ff88d1f 3fe0d471 bf42b04e 3f48b19e 3fad8f69 bdc92b19 3ccb3b0b 3fb2e6e1 3f846759 bf816e20 3f5a725c 3f9ec501 3f91842e bf01025d bfa99d57 bfca47f4 bfa65abd bf33e226 3fd783de bf7cc3cb bf0f075c bff872b8 be8375a6 bf06db0c 3f8fb409 bf997dee 3f12b7e7 3f9a6d90 bfd8fb34 bfa250bc 3fbb104f bf8ee80a bf9cb8ad 3ff01b61 bfd761b1 3f28c474 3f6ea68f bf8e88a6 beda9914 3fe487ea 3bb4ab70 3f28dcf5 bfacfeed 3e902428 be983667 bc2a19e7 3fa3db6a 3f80ccca bf4fcb57 beea4243 bf897596 3fc2c68a 3fb1250d 3f076544 3fbccded bfc7b839 bfa725f2 bfc8fb84 3fe553d2 bef869d7 bff334a7 bfcf8e9f bf60fb17 3defe366 bfbac8d7 bd4d9769 3deeb3c3 bfbdc411 bfa06b99 bfc1daf0 3fb2ffe7 be6d8419 bf3edce8 3ee922da be4825e5 bfb518cd 3fdcc77d 3f89d1bb bf8d401b bf63221f 3e8bbafc bfa6c10f 3ffe9528 bfb0b8af bf818881 3f551b39 bfd02ec8 3f0d453d 3e8c5b22 be053f30 3fd43ad6 bfe2db9e 3f663956 bf2a4633 bf8d00f3 3eddbca4 bfd1745c bea1b675 3fbebc28 bfc224e4 3fc26f39 3fd6d156 bd10bb5d bfc2cf31 3dfdcf9f 3f3b1eee bfea10f5 be3820d6 bff2b539 befe54bb bfd402da bfca6667 3d802f73 3fcd6c14 3f043146 be99835a bfb5c04c bfd088fd bef77e9e 3f4849d6 3f3dd236 3ff7e58b 3f166af0 3fe154c0 3fddf30c 3eaa6514 bf906a4e 3f3e2756 bfcd7154 3e3b0795 bf5233a9 3e5f640e 3f174125 bf0d00b4 3f7ffb59 3ff47004 bf91a325 3f49f834 3fabeba9 3f83b9fb 3f1138bc bc93a1b1 bf5eff3b bf636c61 3faae92e be9baddb bf289bcd 3e381a34 3f77c641 3f53d46f bff230b3 3f4618b2 3e460c7c 3f25ebd4 bfe16703 3fd1a53a 3f1552e1 3fb32855 bf0f1ab2 be978dc1 bed53ccc bfbac03d 3f77a9d1 3f6721a3 3fd4ad29 3fa8f05f beb64292 3f9f3d6c 3f5402af bff5b4aa 3fca8248 bfee5076 bfec4ea3 bf8ec85e 3d8c6506 bfacc485 bff773e9 bfd35e08 3f111928 bff187a9 bfc58898 3f653ae5 bfad0468 bf95653d bff9bc1f beb814a9 bfa23ed8 be801cd8 3f240a41 bf8e7dab 3f9552e6 3e847c0d becd43d3 3ffecd0d be988b34 3f23a466 3fd494c7 3f9fe410 bf6da3e2 bdd736a5 3f825809 bfaa17cd bf59a3c6 bfe71030 3f689686 3fefd39a 3febabfb bfe21379 bec8ed1e be18ee80 3f818fef 3fad1a0a 3f828734 3fe97c94 bfa50306 3fdb6970 3efce71f 3f98172d 3faaab49 3f7cf168 bf7c1589 3f593f7f bf16302b 3eea10fc 3e339532 3ee59cdc 3f86b5ee 3effe338 bf5df57c 3fd22133 bf51ae76 3fc61526 3fa6c201 bff749f4 bf2b49a3 3f9954fb bff533a5 be41b0bc 3fde9511 3fa90604 bed2d55c bd9b01c5 bf85fc72 beda75f8 bf3f01db bfeec3d5 bf9feaa0 bf8b71d4 3fe623bb 3f35e84e bfeffa38 3eba3326 3e9c94cb 3e98b7f5 bfcd24d1 bf7be354 bfde29e1 3f4c9933 3f0a44e6 3f95200c 3f8a0a5a bf4410f5 bfc57572 bf44980e be07a0d5 bed1eb2d bfb4c0cf 3ff8f9eb 3f4e0583 3f210d46 3ff2d2aa bf2e80bd 3ed77b7e bff05111 3fd66edd be908bde bdd1fe10 be9190c2 bf6877fa bf969a8f 3f96698d 3fdd53bb 3fafb646 bff655ba bfd353cc bf16bebc 3f64e45e 3ebb67a8 3fb73afd bfdba224 3fd5a602 3fd8b3c2
arg view str whole
arg axis int 2
out float32 3,9 : be964a7e be03a206 bc0213cd bec29fd8 be9b9f5a be02a21e 3d260b98 3d1463eb 3e9cccd5 3c33332d 3dd5b036 3d85c1a0 3e388046 bec716b3 3d9f7e4f bed9a6f8 be0c10cf bec17725 3e436177 3e7f99d8 3e5e2f1d bf426d4e 3e8d5aae 3f08c7ba be8185b8 bcea4c12 3dc4205e
case float32/3x9x20-transposed-all
tol 0
in x float32 3,9,20 : 3f33a466 bf9c250f bf5b2038 be455e19 3f7cc825 3e8605c4 3f4dea53 3fa4c195 bfb1011a 3f781277 bfda98c9 3f62d332 bf1f0b77 bfa34951 3fd560b5 3f20c3fd bfe46e18 bfbd6496 bfe6d768 bfdea47f bf7decb3 be05f53f bf5aa718 3fc0e7c9 3fa6d9df 3db513dd 3e088e56 bff067c9 3e53b122 3d9c6cd4 bf5c8a1a 3f68cde6 bf73bcda be221197 3faace74 bfd9381b 3f97f394 3f648d62 bfb3f8f9 bfa3df46 bd71c343 3fa7b312 bf08574e bfc5412d bf8bd78f 3d4da761 3fe07dcc bf83cb90 bfbdbbbc 3f6dffda bd1f893a bf095acb 3c0ba134 3f43b8a8 bf98049e beee27f6 bf103015 3fe2d5bb 3f049812 3fa1a3a6 bffabec4 3e2d55a4 3f44737c 3ecc971f 3eaa8d67 bd4112f0 3e275f51 bf8b15ba 3f0d0459 bfe1e085 3ee9582a bff239a2 bfbc8f65 3f5173e1 bfded343 bff511f3 bfb04d67 bf1925d9 3f5a70ef 3fdec8d7 bffb9650 bfa79852 bf9f19d4 bece6c41 3f6f23d6 bebfd5d8 bfbd662b 3d7e9f06 bfbc84d0 bfb15f51 be4960c0 3fcb6b17 3fbe031d 3fc356a0 bf4ba854 bfbf6bbf 3e48564b bf8d0658 3ff838d1 bf162ce9 bfca7d3f bffd3aa3 bed21ed7 3fcdda39 bf257bf1 bfe80540 bfc41581 3f3c8152 bf6dc22f bf546e62 3f7d770c bec1ae3a 3f111051 3f31b2e4 bff19ae8 3fd2bf9e bf3e419f 3eee538b 3fd46951 3fe7ccbe bcba8fc4 3ecc0de5 bed2230a 3f01e16d 3fb6eb07 bdcc6375 3f58d469 3f642246 3ff45c3a bfcd6989 3fac03f9 3f1fde7a bfcdc0a7 3facfaa5 3f3a6bb7 bfa9019a bff468f4 be864659 bfb196e1 bf1839a4 3e91a244 bfd2db90 3fe3c2dc bfa687df bf7aeeac bfa63692 3fb8bc2e bed40ad1 3fe8fc72 bf9a5a6d bff79181 3fd769d4 bf6c2e21 bef22636 be79be19 3f63ab07 3fac3080 3ea79eb3 3ff2cb1c bea5bf89 3fbceb83 be8b87c5 3f8ffb6b 3fd92edc 3fc9467d 3f10435b becf99ba 3e2cefb7 bf0e8700 be9242e7 3ef05c5f 3ef6c8fe 3ebe2375 3e86e603 bed7fc44 3ec83e7d 3ccbcd3d 3fd593ef bfe8fe99 bec57fdb bf8bf152 3f865f7e 3f771053 bea02613 bf9689c1 3ef63cfb 3f4b61e1 3ea6224a 3ff9506b bffee30b bfc3e5e8 3fd10f92 3faeadb6 3f81210b 3f8a4dcc bfb7e2cd bf420303 bf6bb258 3f1df7a8 bfea1dc1 be8d117d bf973e79 3e276bd6 3fd9afff bed74920 3fa2c2f3 3f8ea4da 3f93ae85 bceabd27 bf8de62a bf31028c 3fad0797 3fb88193 bf6e061e bf3c060d bfd6ec95 3f584c83 bd44f457 bfa8310b 3fba6be9 3f552ded bfb249f5 bf7a2220 3fdcc256 bf91f657 3ea23a56 bfc6f2e7 3ff74566 3e95480c bfe8d214 bf6b8ad3 3fd91388 bfc62cb2 3fbc7ab5 3fafafe5 3ff48f97 3f8f802e bf961020 bfb2d3d0 3f0ea271 bf88b671 3f442f4b bfa611e9 bca1b789 bf7b784d bfaf21ad 3d9e0f1e bf82f4ff 3ff88d1f 3fe0d471 bf42b04e 3f48b19e 3fad8f69 bdc92b19 3ccb3b0b 3fb2e6e1 3f846759 bf816e20 3f5a725c 3f9ec501 3f91842e bf01025d bfa99d57 bfca47f4 bfa65abd bf33e226 3fd783de bf7cc3cb bf0f075c bff872b8 be8375a6 bf06db0c 3f8fb409 bf997dee 3f12b7e7 3f9a6d90 bfd8fb34 bfa250bc 3fbb104f bf8ee80a bf9cb8ad 3ff01b61 bfd761b1 3f28c474 3f6ea68f bf8e88a6 beda9914 3fe487ea 3bb4ab70 3f28dcf5 bfacfeed 3e902428 be983667 bc2a19e7 3fa3db6a 3f80ccca bf4fcb57 beea4243 bf897596 3fc2c68a 3fb1250d 3f076544 3fbccded bfc7b839 bfa725f2 bfc8fb84 3fe553d2 bef869d7 bff334a7 bfcf8e9f bf60fb17 3defe366 bfbac8d7 bd4d9769 3deeb3c3 bfbdc411 bfa06b99 bfc1daf0 3fb2ffe7 be6d8419 bf3edce8 3ee922da be4825e5 bfb518cd 3fdcc77d 3f89d1bb bf8d401b bf63221f 3e8bbafc bfa6c10f 3ffe9528 bfb0b8af bf818881 3f551b39 bfd02ec8 3f0d453d 3e8c5b22 be053f30 3fd43ad6 bfe2db9e 3f663956 bf2a4633 bf8d00f3 3eddbca4 bfd1745c bea1b675 3fbebc28 bfc224e4 3fc26f39 3fd6d156 bd10bb5d bfc2cf31 3dfdcf9f 3f3b1eee bfea10f5 be3820d6 bff2b539 befe54bb bfd402da bfca6667 3d802f73 3fcd6c14 3f043146 be99835a bfb5c04c bfd088fd bef77e9e 3f4849d6 3f3dd236 3ff7e58b 3f166af0 3fe154c0 3fddf30c 3eaa6514 bf906a4e 3f3e2756 bfcd7154 3e3b0795 bf5233a9 3e5f640e 3f174125 bf0d00b4 3f7ffb59 3ff47004 bf91a325 3f49f834 3fabeba9 3f83b9fb 3f1138bc bc93a1b1 bf5eff3b bf636c61 3faae92e be9baddb bf289bcd 3e381a34 3f77c641 3f53d46f bff230b3 3f4618b2 3e460c7c 3f25ebd4 bfe16703 3fd1a53a 3f1552e1 3fb32855 bf0f1ab2 be978dc1 bed53ccc bfbac03d 3f77a9d1 3f6721a3 3fd4ad29 3fa8f05f beb64292 3f9f3d6c 3f5402af bff5b4aa 3fca8248 bfee5076 bfec4ea3 bf8ec85e 3d8c6506 bfacc485 bff773e9 bfd35e08 3f111928 bff187a9 bfc58898 3f653ae5 bfad0468 bf95653d bff9bc1f beb814a9 bfa23ed8 be801cd8 3f240a41 bf8e7dab 3f9552e6 3e847c0d becd43d3 3ffecd0d be988b34 3f23a466 3fd494c7 3f9fe410 bf6da3e2 bdd736a5 3f825809 bfaa17cd bf59a3c6 bfe71030 3f689686 3fefd39a 3febabfb bfe21379 bec8ed1e be18ee80 3f818fef 3fad1a0a 3f828734 3fe97c94 bfa50306 3fdb6970 3efce71f 3f98172d 3faaab49 3f7cf168 bf7c1589 3f593f7f bf16302b 3eea10fc 3e339532 3ee59cdc 3f86b5ee 3effe338 bf5df57c 3fd22133 bf51ae76 3fc61526 3fa6c201 bff749f4 bf2b49a3 3f9954fb bff533a5 be41b0bc 3fde9511 3fa90604 bed2d55c bd9b01c5 bf85fc72 beda75f8 bf3f01db bfeec3d5 bf9feaa0 bf8b71d4 3fe623bb 3f35e84e bfeffa38 3eba3326 3e9c94cb 3e98b7f5 bfcd24d1 bf7be354 bfde29e1 3f4c9933 3f0a44e6 3f95200c 3f8a0a5a bf4410f5 bfc57572 bf44980e be07a0d5 bed1eb2d bfb4c0cf 3ff8f9eb 3f4e0583 3f210d46 3ff2d2aa bf2e80bd 3ed77b7e bff05111 3fd66edd be908bde bdd1fe10 be9190c2 bf6877fa bf969a8f 3f96698d 3fdd53bb 3fafb646 bff655ba bfd353cc bf16bebc 3f64e45e 3ebb67a8 3fb73afd bfdba224 3fd5a602 3fd8b3c2
arg view str transposed
arg axis none
out float32 - : bd3a01f9
case float32/3x9x20-transposed-axis0
tol 0
in x float32 3,9,20 : 3f33a466 bf9c250f bf5b2038 be455e19 3f7cc825 3e8605c4 3f4dea53 3fa4c195 bfb1011a 3f781277 bfda98c9 3f62d332 bf1f0b77 bfa34951 3fd560b5 3f20c3fd bfe46e18 bfbd6496 bfe6d768 bfdea47f bf7decb3 be05f53f bf5aa718 3fc0e7c9 3fa6d9df 3db513dd 3e088e56 bff067c9 3e53b122 3d9c6cd4 bf5c8a1a 3f68cde6 bf73bcda be221197 3faace74 bfd9381b 3f97f394 3f648d62 bfb3f8f9 bfa3df46 bd71c343 3fa7b312 bf08574e bfc5412d bf8bd78f 3d4da761 3fe07dcc bf83cb90 bfbdbbbc 3f6dffda bd1f893a bf095acb 3c0ba134 3f43b8a8 bf98049e beee27f6 bf103015 3fe2d5bb 3f049812 3fa1a3a6 bffabec4 3e2d55a4 3f44737c 3ecc971f 3eaa8d67 bd4112f0 3e275f51 bf8b15ba 3f0d0459 bfe1e085 3ee9582a bff239a2 bfbc8f65 3f5173e1 bfded343 bff511f3 bfb04d67 bf1925d9 3f5a70ef 3fdec8d7 bffb9650 bfa79852 bf9f19d4 bece6c41 3f6f23d6 bebfd5d8 bfbd662b 3d7e9f06 bfbc84d0 bfb15f51 be4960c0 3fcb6b17 3fbe031d 3fc356a0 bf4ba854 bfbf6bbf 3e48564b bf8d0658 3ff838d1 bf162ce9 bfca7d3f bffd3aa3 bed21ed7 3fcdda39 bf257bf1 bfe80540 bfc41581 3f3c8152 bf6dc22f bf546e62 3f7d770c bec1ae3a 3f111051 3f31b2e4 bff19ae8 3fd2bf9e bf3e419f 3eee538b 3fd46951 3fe7ccbe bcba8fc4 3ecc0de5 bed2230a 3f01e16d 3fb6eb07 bdcc6375 3f58d469 3f642246 3ff45c3a bfcd6989 3fac03f9 3f1fde7a bfcdc0a7 3facfaa5 3f3a6bb7 bfa9019a bff468f4 be864659 bfb196e1 bf1839a4 3e91a244 bfd2db90 3fe3c2dc bfa687df bf7aeeac bfa63692 3fb8bc2e bed40ad1 3fe8fc72 bf9a5a6d bff79181 3fd769d4 bf6c2e21 bef22636 be79be19 3f63ab07 3fac3080 3ea79eb3 3ff2cb1c bea5bf89 3fbceb83 be8b87c5 3f8ffb6b 3fd92edc 3fc9467d 3f10435b becf99ba 3e2cefb7 bf0e8700 be9242e7 3ef05c5f 3ef6c8fe 3ebe2375 3e86e603 bed7fc44 3ec83e7d 3ccbcd3d 3fd593ef bfe8fe99 bec57fdb bf8bf152 3f865f7e 3f771053 bea02613 bf9689c1 3ef63cfb 3f4b61e1 3ea6224a 3ff9506b bffee30b bfc3e5e8 3fd10f92 3faeadb6 3f81210b 3f8a4dcc bfb7e2cd bf420303 bf6bb258 3f1df7a8 bfea1dc1 be8d117d bf973e79 3e276bd6 3fd9afff bed74920 3fa2c2f3 3f8ea4da 3f93ae85 bceabd27 bf8de62a bf31028c 3fad0797 3fb88193 bf6e061e bf3c060d bfd6ec95 3f584c83 bd44f457 bfa8310b 3fba6be9 3f552ded bfb249f5 bf7a2220 3fdcc256 bf91f657 3ea23a56 bfc6f2e7 3ff74566 3e95480c bfe8d214 bf6b8ad3 3fd91388 bfc62cb2 3fbc7ab5 3fafafe5 3ff48f97 3f8f802e bf961020 bfb2d3d0 3f0ea271 bf88b671 3f442f4b bfa611e9 bca1b789 bf7b784d bfaf21ad 3d9e0f1e bf82f4ff 3ff88d1f 3fe0d471 bf42b04e 3f48b19e 3fad8f69 bdc92b19 3ccb3b0b 3fb2e6e1 3f846759 bf816e20 3f5a725c 3f9ec501 3f91842e bf01025d bfa99d57 bfca47f4 bfa65abd bf33e226 3fd783de bf7cc3cb bf0f075c bff872b8 be8375a6 bf06db0c 3f8fb409 bf997dee 3f12b7e7 3f9a6d90 bfd8fb34 bfa250bc 3fbb104f bf8ee80a bf9cb8ad 3ff01b61 bfd761b1 3f28c474 3f6ea68f bf8e88a6 beda9914 3fe487ea 3bb4ab70 3f28dcf5 bfacfeed 3e902428 be983667 bc2a19e7 3fa3db6a 3f80ccca bf4fcb57 beea4243 bf897596 3fc2c68a 3fb1250d 3f076544 3fbccded bfc7b839 bfa725f2 bfc8fb84 3fe553d2 bef869d7 bff334a7 bfcf8e9f bf60fb17 3defe366 bfbac8d7 bd4d9769 3deeb3c3 bfbdc411 bfa06b99 bfc1daf0 3fb2ffe7 be6d8419 bf3edce8 3ee922da be4825e5 bfb518cd 3fdcc77d 3f89d1bb bf8d401b bf63221f 3e8bbafc bfa6c10f 3ffe9528 bfb0b8af bf818881 3f551b39 bfd02ec8 3f0d453d 3e8c5b22 be053f30 3fd43ad6 bfe2db9e 3f663956 bf2a4633 bf8d00f3 3eddbca4 bfd1745c bea1b675 3fbebc28 bfc224e4 3fc26f39 3fd6d156 bd10bb5d bfc2cf31 3dfdcf9f 3f3b1eee bfea10f5 be3820d6 bff2b539 befe54bb bfd402da bfca6667 3d802f73 3fcd6c14 3f043146 be99835a bfb5c04c bfd088fd bef77e9e 3f4849d6 3f3dd236 3ff7e58b 3f166af0 3fe154c0 3fddf30c 3eaa6514 bf906a4e 3f3e2756 bfcd7154 3e3b0795 bf5233a9 3e5f640e 3f174125 bf0d00b4 3f7ffb59 3ff47004 bf91a325 3f49f834 3fabeba9 3f83b9fb 3f1138bc bc93a1b1 bf5eff3b bf636c61 3faae92e be9baddb bf289bcd 3e381a34 3f77c641 3f53d46f bff230b3 3f4618b2 3e460c7c 3f25ebd4 bfe16703 3fd1a53a 3f1552e1 3fb32855 bf0f1ab2 be978dc1 bed53ccc bfbac03d 3f77a9d1 3f6721a3 3fd4ad29 3fa8f05f beb64292 3f9f3d6c 3f5402af bff5b4aa 3fca8248 bfee5076 bfec4ea3 bf8ec85e 3d8c6506 bfacc485 bff773e9 bfd35e08 3f111928 bff187a9 bfc58898 3f653ae5 bfad0468 bf95653d bff9bc1f beb814a9 bfa23ed8 be801cd8 3f240a41 bf8e7dab 3f9552e6 3e847c0d becd43d3 3ffecd0d be988b34 3f23a466 3fd494c7 3f9fe410 bf6da3e2 bdd736a5 3f825809 bfaa17cd bf59a3c6 bfe71030 3f689686 3fefd39a 3febabfb bfe21379 bec8ed1e be18ee80 3f818fef 3fad1a0a 3f828734 3fe97c94 bfa50306 3fdb6970 3efce71f 3f98172d 3faaab49 3f7cf168 bf7c1589 3f593f7f bf16302b 3eea10fc 3e339532 3ee59cdc 3f86b5ee 3effe338 bf5df57c 3fd22133 bf51ae76 3fc61526 3fa6c201 bff749f4 bf2b49a3 3f9954fb bff533a5 be41b0bc 3fde9511 3fa90604 bed2d55c bd9b01c5 bf85fc72 beda75f8 bf3f01db bfeec3d5 bf9feaa0 bf8b71d4 3fe623bb 3f35e84e bfeffa38 3eba3326 3e9c94cb 3e98b7f5 bfcd24d1 bf7be354 bfde29e1 3f4c9933 3f0a44e6 3f95200c 3f8a0a5a bf4410f5 bfc57572 bf44980e be07a0d5 bed1eb2d bfb4c0cf 3ff8f9eb 3f4e0583 3f210d46 3ff2d2aa bf2e80bd 3ed77b7e bff05111 3fd66edd be908bde bdd1fe10 be9190c2 bf6877fa bf969a8f 3f96698d 3fdd53bb 3fafb646 bff655ba bfd353cc bf16bebc 3f64e45e 3ebb67a8 3fb73afd bfdba224 3fd5a602 3fd8b3c2
arg view str transposed
arg axis int 0
out float32 9,3 : be964a7e 3c33332d 3e436177 be03a206 3dd5b036 3e7f99d8 bc0213cd 3d85c1a0 3e5e2f1d bec29fd8 3e388046 bf426d4e be9b9f5a bec716b3 3e8d5aae be02a21e 3d9f7e4f 3f08c7ba 3d260b98 bed9a6f8 be8185b8 3d1463eb be0c10cf bcea4c12 3e9cccd5 bec17725 3dc4205e
case float32/3x9x20-transposed-axis2
tol 0
in x float32 3,9,20 : 3f33a466 bf9c250f bf5b2038 be455e19 3f7cc825 3e8605c4 3f4dea53 3fa4c195 bfb1011a 3f781277 bfda98c9 3f62d332 bf1f0b77 bfa34951 3fd560b5 3f20c3fd bfe46e18 bfbd6496 bfe6d768 bfdea47f bf7decb3 be05f53f bf5aa718 3fc0e7c9 3fa6d9df 3db513dd 3e088e56 bff067c9 3e53b122 3d9c6cd4 bf5c8a1a 3f68cde6 bf73bcda be221197 3faace74 bfd9381b 3f97f394 3f648d62 bfb3f8f9 bfa3df46 bd71c343 3fa7b312 bf08574e bfc5412d bf8bd78f 3d4da761 3fe07dcc bf83cb90 bfbdbbbc 3f6dffda bd1f893a bf095acb 3c0ba134 3f43b8a8 bf98049e beee27f6 bf103015 3fe2d5bb 3f049812 3fa1a3a6 bffabec4 3e2d55a4 3f44737c 3ecc971f 3eaa8d67 bd4112f0 3e275f51 bf8b15ba 3f0d0459 bfe1e085 3ee9582a bff239a2 bfbc8f65 3f5173e1 bfded343 bff511f3 bfb04d67 bf1925d9 3f5a70ef 3fdec8d7 bffb9650 bfa79852 bf9f19d4 bece6c41 3f6f23d6 bebfd5d8 bfbd662b 3d7e9f06 bfbc84d0 bfb15f51 be4960c0 3fcb6b17 3fbe031d 3fc356a0 bf4ba854 bfbf6bbf 3e48564b bf8d0658 3ff838d1 bf162ce9 bfca7d3f bffd3aa3 bed21ed7 3fcdda39 bf257bf1 bfe80540 bfc41581 3f3c8152 bf6dc22f bf546e62 3f7d770c bec1ae3a 3f111051 3f31b2e4 bff19ae8 3fd2bf9e bf3e419f 3eee538b 3fd46951 3fe7ccbe bcba8fc4 3ecc0de5 bed2230a 3f01e16d 3fb6eb07 bdcc6375 3f58d469 3f642246 3ff45c3a bfcd6989 3fac03f9 3f1fde7a bfcdc0a7 3facfaa5 3f3a6bb7 bfa9019a bff468f4 be864659 bfb196e1 bf1839a4 3e91a244 bfd2db90 3fe3c2dc bfa687df bf7aeeac bfa63692 3fb8bc2e bed40ad1 3fe8fc72 bf9a5a6d bff79181 3fd769d4 bf6c2e21 bef22636 be79be19 3f63ab07 3fac3080 3ea79eb3 3ff2cb1c bea5bf89 3fbceb83 be8b87c5 3f8ffb6b 3fd92edc 3fc9467d 3f10435b becf99ba 3e2cefb7 bf0e8700 be9242e7 3ef05c5f 3ef6c8fe 3ebe2375 3e86e603 bed7fc44 3ec83e7d 3ccbcd3d 3fd593ef bfe8fe99 bec57fdb bf8bf152 3f865f7e 3f771053 bea02613 bf9689c1 3ef63cfb 3f4b61e1 3ea6224a 3ff9506b bffee30b bfc3e5e8 3fd10f92 3faeadb6 3f81210b 3f8a4dcc bfb7e2cd bf420303 bf6bb258 3f1df7a8 bfea1dc1 be8d117d bf973e79 3e276bd6 3fd9afff bed74920 3fa2c2f3 3f8ea4da 3f93ae85 bceabd27 bf8de62a bf31028c 3fad0797 3fb88193 bf6e061e bf3c060d bfd6ec95 3f584c83 bd44f457 bfa8310b 3fba6be9 3f552ded bfb249f5 bf7a2220 3fdcc256 bf91f657 3ea23a56 bfc6f2e7 3ff74566 3e95480c bfe8d214 bf6b8ad3 3fd91388 bfc62cb2 3fbc7ab5 3fafafe5 3ff48f97 3f8f802e bf961020 bfb2d3d0 3f0ea271 bf88b671 3f442f4b bfa611e9 bca1b789 bf7b784d bfaf21ad 3d9e0f1e bf82f4ff 3ff88d1f 3fe0d471 bf42b04e 3f48b19e 3fad8f69 bdc92b19 3ccb3b0b 3fb2e6e1 3f846759 bf816e20 3f5a725c 3f9ec501 3f91842e bf01025d bfa99d57 bfca47f4 bfa65abd bf33e226 3fd783de bf7cc3cb bf0f075c bff872b8 be8375a6 bf06db0c 3f8fb409 bf997dee 3f12b7e7 3f9a6d90 bfd8fb34 bfa250bc 3fbb104f bf8ee80a bf9cb8ad 3ff01b61 bfd761b1 3f28c474 3f6ea68f bf8e88a6 beda9914 3fe487ea 3bb4ab70 3f28dcf5 bfacfeed 3e902428 be983667 bc2a19e7 3fa3db6a 3f80ccca bf4fcb57 beea4243 bf897596 3fc2c68a 3fb1250d 3f076544 3fbccded bfc7b839 bfa725f2 bfc8fb84 3fe553d2 bef869d7 bff334a7 bfcf8e9f bf60fb17 3defe366 bfbac8d7 bd4d9769 3deeb3c3 bfbdc411 bfa06b99 bfc1daf0 3fb2ffe7 be6d8419 bf3edce8 3ee922da be4825e5 bfb518cd 3fdcc77d 3f89d1bb bf8d401b bf63221f 3e8bbafc bfa6c10f 3ffe9528 bfb0b8af bf818881 3f551b39 bfd02ec8 3f0d453d 3e8c5b22 be053f30 3fd43ad6 bfe2db9e 3f663956 bf2a4633 bf8d00f3 3eddbca4 bfd1745c bea1b675 3fbebc28 bfc224e4 3fc26f39 3fd6d156 bd10bb5d bfc2cf31 3dfdcf9f 3f3b1eee bfea10f5 be3820d6 bff2b539 befe54bb bfd402da bfca6667 3d802f73 3fcd6c14 3f043146 be99835a bfb5c04c bfd088fd bef77e9e 3f4849d6 3f3dd236 3ff7e58b 3f166af0 3fe154c0 3fddf30c 3eaa6514 bf906a4e 3f3e2756 bfcd7154 3e3b0795 bf5233a9 3e5f640e 3f174125 bf0d00b4 3f7ffb59 3ff47004 bf91a325 3f49f834 3fabeba9 3f83b9fb 3f1138bc bc93a1b1 bf5eff3b bf636c61 3faae92e be9baddb bf289bcd 3e381a34 3f77c641 3f53d46f bff230b3 3f4618b2 3e460c7c 3f25ebd4 bfe16703 3fd1a53a 3f1552e1 3fb32855 bf0f1ab2 be978dc1 bed53ccc bfbac03d 3f77a9d1 3f6721a3 3fd4ad29 3fa8f05f beb64292 3f9f3d6c 3f5402af bff5b4aa 3fca8248 bfee5076 bfec4ea3 bf8ec85e 3d8c6506 bfacc485 bff773e9 bfd35e08 3f111928 bff187a9 bfc58898 3f653ae5 bfad0468 bf95653d bff9bc1f beb814a9 bfa23ed8 be801cd8 3f240a41 bf8e7dab 3f9552e6 3e847c0d becd43d3 3ffecd0d be988b34 3f23a466 3fd494c7 3f9fe410 bf6da3e2 bdd736a5 3f825809 bfaa17cd bf59a3c6 bfe71030 3f689686 3fefd39a 3febabfb bfe21379 bec8ed1e be18ee80 3f818fef 3fad1a0a 3f828734 3fe97c94 bfa50306 3fdb6970 3efce71f 3f98172d 3faaab49 3f7cf168 bf7c1589 3f593f7f bf16302b 3eea10fc 3e339532 3ee59cdc 3f86b5ee 3effe338 bf5df57c 3fd22133 bf51ae76 3fc61526 3fa6c201 bff749f4 bf2b49a3 3f9954fb bff533a5 be41b0bc 3fde9511 3fa90604 bed2d55c bd9b01c5 bf85fc72 beda75f8 bf3f01db bfeec3d5 bf9feaa0 bf8b71d4 3fe623bb 3f35e84e bfeffa38 3eba3326 3e9c94cb 3e98b7f5 bfcd24d1 bf7be354 bfde29e1 3f4c9933 3f0a44e6 3f95200c 3f8a0a5a bf4410f5 bfc57572 bf44980e be07a0d5 bed1eb2d bfb4c0cf 3ff8f9eb 3f4e0583 3f210d46 3ff2d2aa bf2e80bd 3ed77b7e bff05111 3fd66edd be908bde bdd1fe10 be9190c2 bf6877fa bf969a8f 3f96698d 3fdd53bb 3fafb646 bff655ba bfd353cc bf16bebc 3f64e45e 3ebb67a8 3fb73afd bfdba224 3fd5a602 3fd8b3c2
arg view str transposed
arg axis int 2
out float32 20,9 : bde09629 be66f067 3ea50de5 bfcfebf3 bed1d974 bf18747b 3f635335 bd540758 3f6e9a09 3ef4de04 bf1efe52 3e40fd68 bd759580 3d7225e0 3f12e8e1 beab6fcc be98867c bf703968 3e5581d7 3dd32893 bf8b8be9 be1d84f1 bf749150 bf904ecf 3e0700ec bbcce600 3f10f0e3 be8972d3 3fda57ef 3f1b6eed bea5877a bee56bc1 3fa9e1f7 3d45e50b bf9ddb72 3f1da75d bf0943fc bdade84b bf0cc2f9 bf5c5dcf 3edd0ff1 3e85141f bf18f460 bea9224d bd633d55 be974b11 3f376033 3f16c2c4 bf82d819 3d6a904b bf144f26 bf1ea537 3e4514b1 bc480560 3ebe5ded 3f5d16df bdf5626b 3e89cc95 be7735fb be55814d 3fbac65d 3e9628b3 3d71128b 3f4c4a0d 3dd003d0 3e4ee665 bfaa8620 beafd5cb 3f95c06d 3f135321 bd3a27ab bf576ba8 3edef5e5 3e7e6979 bf0925f3 3ea208f0 beaceb47 bf22cf75 be097a0b 3f8751d9 3f366384 3e9c0fa4 beb33d30 bf486198 3e976c7e bfc6a347 3e6792c3 bf8ce2c1 bf8bb6a7 3f853173 bf6230d0 bf4ed94b 3b3778ab bf0d59ad bede79db bea1cf51 be46900c befded0f 3f1a2fad 3fb699f9 3eea4b23 3f2ff9f8 bf422eb5 be7d86fd 3df60938 3dd6ffc8 be1ef25b bf7cf71d 3f536759 3f1bb2e3 3d265260 bf307d68 3f9600cd 3e17cde3 bfa2ae24 bf306273 bec53d47 3cb41540 beed964c 3f97c278 3df60b19 3f3bc833 3ec13b47 be408fc8 bc89e505 3e0a6ef0 3f0a2d77 bca034c0 bd698e90 bf7e98cb 3f0a2283 3e17e680 be0a196c bf8c0d1e bee77d1f bcb3c2f5 bf886079 3f658204 be82edb5 bf2f611b 3f8681bd bfa61280 3f907b59 3e450e7c bfb0f5a5 3f7ffdf9 3eec8ca4 3dcb5063 bf217277 bf4eab7b bee8ebc1 3f4edc07 be161d68 bf3d3de0 3f0eb0d9 bee13ebf bf68547b bf56f898 3f0cc3ae beb5f5d4 3e8d088d be39b3b5 bf2b4e45 bfc4c8e8 3e6ff158 3f752db3 3fbc485b bd9f6800 bf1f0b77 3fe89d89 bf1a3cf7 bf8ef1ea 3ea22150 bc649955 3f8a399f bdef6d15 3fd03825 be1e0174 bf6d07e9 bdbb0deb
case float32/300-reversed
tol 0
in x float32 300 : 3f8d2e16 3f35cb6b bff22099 3f2ef898 bff2fd4d bfae3907 3f9933f5 bfbd222a 3fadb584 3f75ad5c 3f9c18e5 bf763c42 3e440e9a 3f599283 bfe036e4 3e189d87 bd5b7b16 3ef7e742 bfa50b0a 3f9eb674 bfa2e692 3f1ae1c8 bea0d9ef 3e9e8480 bf542754 be71be36 3ff29430 be8a2a72 beb24f9d 3fcdb849 3d670cda bf760957 3ffae29c be78c069 3ff4e0b0 bf8e876d bf49d6cc bfb97b8b bf67b760 bfa8e5d1 bff90b52 bed0c450 3ec86f11 3e0fa525 bdc3129e 3f9b5b30 bfe83db2 bf22c7ea bf3bc8e8 3f9bbe92 3c6565d7 3f6d9cd6 bd678033 3e274227 bff3c0a4 3fcd6537 bfd3bae4 bfaa0924 3ecc7100 bfe921bd bf4e034f 3f703551 bf0e249a bf0b641d 3f55b89f 3e577b3b bf8fe7ad 3f9547b5 bfcebfc5 3f33d26c be589ec5 3febc015 bfafef65 3f1126c9 3fbb2d90 bfeeab06 bf7e7b28 3fb41e26 bfd7902e bf1897c2 bfa2da70 bffa1e87 bff72a10 3f0413b4 3f83ecb1 3fb16334 3f3522f1 3e38d51d 3f8e27fa bfc05c1b 3f4a84e3 bffd316b 3f86c658 be67741a bf3bd35f bfe95ff7 3f8d466d b7fd6f94 bffb1c4f 3f51b00b bf9e0b80 3f5b081b 3f23355d 3fce940a 3e8698a5 3f953be7 be090f3e bf61af01 3fc7964d bf71e244 bfb83436 bfa97e0a 3ed18810 3f8e5b55 3f16d2e9 bed110f8 bc8c8d2b 3f11608b be4ed84a 3d2cd8ec bf5da5b2 bf8d7cd3 3f31eede 3ff4520f bfe02e1d bfa04896 bf56cfc7 bf51ca3f bf8179c8 3f2d69b4 bf2685d0 3fa75707 3fb8cafa bdca50b9 3f39db47 bfaefd8e 3e4e9da5 3f3c464e bfca73f6 3f4face1 3f88ca2b bffc7a16 bf06e98e bf456b4f bf0804c1 3ce4bff6 3fca03a9 3e11fc8b 3fdb3ee8 bf0ae066 3fa61370 3fed04fc bfb0c258 3fadc041 bf67d3b0 3e39b592 3f4188ca 3ddc930e bda6bf82 3f4cd6e6 be18d84a 3ff2c310 bfc45262 3fac5d6a 3e9fe543 bf80080d 3e2c8ac9 bfcab3cd bf2e419b 3f83fd0d 3ef113f5 bf49ab8a bf0b2f50 bece15b3 3f0a439f 3e4790f1 3f895c17 3fbf8352 3e5f190e bfd62fdf 3fd4d850 3fb8af48 bfff817e bf45dada 3d967bfb bfc154f9 bf375fb9 bfdeaf6a bff04a33 3fef89bf bf216e40 bff99d46 3ff92eec 3febe62d 3fefbc2d 3f593b1f bee7a29b 3f8c244b bf4c03ce 3d4b9569 3e8c593d 3e98c7bb bf46d348 3cc0a1b8 bff3390e 3ea69635 bf2c7c7d 3f5d2296 3f7c2abe 3ee3ef42 bfd7465c 3fbf15a6 bf39ddd8 bdafa090 3f7d2160 3e763a7b 3d9bebf1 bf9adc8c beb7dbbf 3f8415cd bf4fc1aa bed05fdf bcce5da2 3f93c304 3faefdf5 3ff51f67 3f41b1da bfbd9400 3eab38c3 bf1dacd1 bf594a85 bd8be760 3e976c9c bf969c69 bfb90f68 bfd11232 beed2987 bf1dc019 bfaadb59 3fa42cc4 3ed3f52c 3fd5fbed bf1f8d38 be000a9d bff629b3 3f2f1504 3ff8e6b2 3f5d6a70 bccb7ac9 bf9bdf10 3ff74335 bf043d36 3ffd684c bfc507e7 bea1277e 3ac555b4 bf89c4b2 bf9efb81 bfdf8180 be1fb2f6 3e426469 be64ef8f 3f98ca40 3f7beef4 bfe3d316 bf1fde22 3f5fbba0 bf142b1b bfe3ea1b bfed628b 3f169a7d 3eef2dd4 be7bde5d 3cee4804 3c939d1b bdeb3ea1 3fb8ced9 3fc0cea0 bff70310 3fd6d878 bfee0fb1 3f92f5b3 bf1a0fdc bf4fff2f bbab60cf bfbe98c3 3feb73aa bf9e163c 3f927f37 bdfbbec3 3fb4eddb bf554fcd 3fdc7788 3f9cf930 3eb34580 bf9109d4 bf1ca641 3fa93ecf bf3267de 3ef79e08
arg view str reversed
arg axis none
out float32 - : bd5211e0
case float32/300-every-second
tol 0
in x float32 300 : 3f8d2e16 3f35cb6b bff22099 3f2ef898 bff2fd4d bfae3907 3f9933f5 bfbd222a 3fadb584 3f75ad5c 3f9c18e5 bf763c42 3e440e9a 3f599283 bfe036e4 3e189d87 bd5b7b16 3ef7e742 bfa50b0a 3f9eb674 bfa2e692 3f1ae1c8 bea0d9ef 3e9e8480 bf542754 be71be36 3ff29430 be8a2a72 beb24f9d 3fcdb849 3d670cda bf760957 3ffae29c be78c069 3ff4e0b0 bf8e876d bf49d6cc bfb97b8b bf67b760 bfa8e5d1 bff90b52 bed0c450 3ec86f11 3e0fa525 bdc3129e 3f9b5b30 bfe83db2 bf22c7ea bf3bc8e8 3f9bbe92 3c6565d7 3f6d9cd6 bd678033 3e274227 bff3c0a4 3fcd6537 bfd3bae4 bfaa0924 3ecc7100 bfe921bd bf4e034f 3f703551 bf0e249a bf0b641d 3f55b89f 3e577b3b bf8fe7ad 3f9547b5 bfcebfc5 3f33d26c be589ec5 3febc015 bfafef65 3f1126c9 3fbb2d90 bfeeab06 bf7e7b28 3fb41e26 bfd7902e bf1897c2 bfa2da70 bffa1e87 bff72a10 3f0413b4 3f83ecb1 3fb16334 3f3522f1 3e38d51d 3f8e27fa bfc05c1b 3f4a84e3 bffd316b 3f86c658 be67741a bf3bd35f bfe95ff7 3f8d466d b7fd6f94 bffb1c4f 3f51b00b bf9e0b80 3f5b081b 3f23355d 3fce940a 3e8698a5 3f953be7 be090f3e bf61af01 3fc7964d bf71e244 bfb83436 bfa97e0a 3ed18810 3f8e5b55 3f16d2e9 bed110f8 bc8c8d2b 3f11608b be4ed84a 3d2cd8ec bf5da5b2 bf8d7cd3 3f31eede 3ff4520f bfe02e1d bfa04896 bf56cfc7 bf51ca3f bf8179c8 3f2d69b4 bf2685d0 3fa75707 3fb8cafa bdca50b9 3f39db47 bfaefd8e 3e4e9da5 3f3c464e bfca73f6 3f4face1 3f88ca2b bffc7a16 bf06e98e bf456b4f bf0804c1 3ce4bff6 3fca03a9 3e11fc8b 3fdb3ee8 bf0ae066 3fa61370 3fed04fc bfb0c258 3fadc041 bf67d3b0 3e39b592 3f4188ca 3ddc930e bda6bf82 3f4cd6e6 be18d84a 3ff2c310 bfc45262 3fac5d6a 3e9fe543 bf80080d 3e2c8ac9 bfcab3cd bf2e419b 3f83fd0d 3ef113f5 bf49ab8a bf0b2f50 bece15b3 3f0a439f 3e4790f1 3f895c17 3fbf8352 3e5f190e bfd62fdf 3fd4d850 3fb8af48 bfff817e bf45dada 3d967bfb bfc154f9 bf375fb9 bfdeaf6a bff04a33 3fef89bf bf216e40 bff99d46 3ff92eec 3febe62d 3fefbc2d 3f593b1f bee7a29b 3f8c244b bf4c03ce 3d4b9569 3e8c593d 3e98c7bb bf46d348 3cc0a1b8 bff3390e 3ea69635 bf2c7c7d 3f5d2296 3f7c2abe 3ee3ef42 bfd7465c 3fbf15a6 bf39ddd8 bdafa090 3f7d2160 3e763a7b 3d9bebf1 bf9adc8c beb7dbbf 3f8415cd bf4fc1aa bed05fdf bcce5da2 3f93c304 3faefdf5 3ff51f67 3f41b1da bfbd9400 3eab38c3 bf1dacd1 bf594a85 bd8be760 3e976c9c bf969c69 bfb90f68 bfd11232 beed2987 bf1dc019 bfaadb59 3fa42cc4 3ed3f52c 3fd5fbed bf1f8d38 be000a9d bff629b3 3f2f1504 3ff8e6b2 3f5d6a70 bccb7ac9 bf9bdf10 3ff74335 bf043d36 3ffd684c bfc507e7 bea1277e 3ac555b4 bf89c4b2 bf9efb81 bfdf8180 be1fb2f6 3e426469 be64ef8f 3f98ca40 3f7beef4 bfe3d316 bf1fde22 3f5fbba0 bf142b1b bfe3ea1b bfed628b 3f169a7d 3eef2dd4 be7bde5d 3cee4804 3c939d1b bdeb3ea1 3fb8ced9 3fc0cea0 bff70310 3fd6d878 bfee0fb1 3f92f5b3 bf1a0fdc bf4fff2f bbab60cf bfbe98c3 3feb73aa bf9e163c 3f927f37 bdfbbec3 3fb4eddb bf554fcd 3fdc7788 3f9cf930 3eb34580 bf9109d4 bf1ca641 3fa93ecf bf3267de 3ef79e08
arg view str every-second
arg axis none
out float32 - : be04857d
case float64/n0
tol 0
in x float64 0 :
out float64 - : fff8000000000000
case float64/n1
tol 0
in x float64 1 : bff42199c41d715a
out float64 - : bff42199c41d715a
case float64/n2
tol 0
in x float64 2 : bff01f266dae52be 3fe38d3e2d047c5c
out float64 - : bfc9621d5cb05240
case float64/n7
tol 0
in x float64 7 : bffe785de0cf09d8 bf88da6f9d568f00 3fb6ce4455fddf20 bfebfd29379a705c bffe02c6dc4e4100 3fe2186bf6d67e7c 3fe9a95fda132fdc
out float64 - : bfdd5a14982dfd26
case float64/n8
tol 0
in x float64 8 : bfdf75f20e0c37f8 bff7cf01665c48ce bff5b68c0b04bc3e 3f7fde57b61cca00 3ff7b18a7e58c500 bfd588333e0e8640 bfff53eae307f5fc 3ffccf984867927e
out float64 - : bfd2bc00447c9b27
case float64/n9
tol 0
in x float64 9 : bfa95daa3bcb4f40 3ffb6f3b98c32eca bfe95001d61787b0 3fd5aa85772df4d8 bff899817fc9047a 3ffd958a61e21c90 bff8845a2d144876 bfa97531f15d6bc0 bfe73b0bcb3181c0
out float64 - : bfb64bae4467a8c7
case float64/n16
tol 0
in x float64 16 : bffa86146d66897c 3ffb024a608783e8 bffe3f3fe235f57c 3ffc2659a9bde6ea bfdd46797546a588 bfea46b76cca261c bff7e5120c1a4206 3ff3b561d4bfc16a 3ff676c4d0e5e8e4 3ffe508da45a4c2c 3ff01e8d5a31e15c 3ffc7058af0aab5e 3fdd7892931d3cf0 3f8c9681f77e9000 bff850804065dd84 3fe8d583c08d9ae4
out float64 - : 3fd0b19c4daaeb38
case float64/n100
tol 0
in x float64 100 : 3fff3f49b6e08d44 bfefef66365f8424 3fed197a7861f51c 3ff6c455f6269e66 3ff89b7bc1145274 3fe91d079518edac 3ffcc7814b6e094a 3fe8ca983591e8f0 3ff5b15abc279db6 3ff2c5dbae8dead6 3ff6e6e845640eb8 bff83811e9541232 3f8c84ebc8608800 bfec1e5120299478 3fc6337cef830ad0 bfe70491eb60cee0 bffe6ec8891c8d80 bfc7d38f8adab030 bff0a079d482ad44 3ff8c7435784e982 bfeddbe2d640f6b0 bffd0fe2ac2ad7e2 bfe5d88537f2ce20 3fc79cfd553fd310 bff63502db67e0f2 bfcbb331a16b59e0 3fff222c6591e3de 3ff689db3e22f8cc bfd9f631870147e8 3fef7241c0706050 3ff0d588abb6125e bffd8d643649016a bfd39d70853faaa0 bffaa236adbf49fc 3ff837a3694b473c 3fb97e2ab99ac160 3fd965ef1526dde0 bfc99f54944fa3a0 3fe02e4617852214 bffa9936b0a07a1e bfef5bd662fd9b78 bfdb235538558d98 bff675c6e6c9d8be 3fe46402b8da29e8 bff7e52d90a9007c 3fe0a50e95c5afac 3fd9245156577428 bff161824084d486 bfeea248366edeec bff90224431d944a bfe9e20914e172ec 3ff5861459810886 3fee962b3ddd66e8 3fd5bd8eb8995148 bffc1451019f3802 3ffd7fcecb3bc2c2 3ffe8c8843e653cc 3febfb9d4dde6b48 3ff506613c0c7d3c bfe0bc1683880ae0 bff377ff0f7aa122 bfffae3473d834f6 bfe08de3498c08b0 bfdd27dd14fc0d70 bfec6ab1e83b4c78 bff7f381b89addd4 bff255ed5f107f78 3fef4fead45f5540 bfcf032ce002d1d0 bfd15c94d4037f90 3ffd742b065712bc 3ff3e8df3b312dc0 3ffe9f120ee8d6e0 bff33ffb466154ee 3ffcb4dd7926d446 3ffbb3503cd00ce6 3ff37cfe2ed4e104 bffc4503eaf9e5d2 3fe0b09e209902d8 bfdd454ebd76fe90 3fe7ad3ec675c6b4 3ff667ab599f80c8 bfccd1fabf1848f0 3ff1f5f7f24abb6e 3fdf998bdc24a8c0 bfff58326cd3e344 3fe3ed89d018dd44 3ff011f189f80cc0 bfc2921ef87e4d90 3ff44041baae75cc 3ff9171e42d06dc8 3ffd9977ec5044ea bfc35a89d0d5a5f0 bfdc57b421941f98 bfe70c6d47cc3bc0 bff6581f2fcc40ba bfd3866614a68eb8 3ff5a85a248b6e14 3fecc4c512e4c1f8 3fec4ffb6fcf7714
out float64 - : 3fbcb002fdb12120
case float64/n129
tol 0
in x float64 129 : 3fb075974d0b84c0 bffc6358237e966c 3fbed7c1ec71f660 bfe9a35e44cefa78 3fcd62c7d20e7d70 3fd0d9fe61cf9350 bff0776079ee7e56 bfd5f8f079a37ea0 bfeb064d42697d44 3fee74805cb7a810 bffe5513b02521ce bfe87f4464b5a888 3fe7f25470b2ca28 bfd925ea9591a880 3ff49ee852db7124 bfb2c5d8893f7e60 3fe0288121399d14 3ff87e3afc6faa7a 3ffd3c817e37405e 3fe979e7bcbbeea4 3fd80cd761d73770 3fcb81e6f4ff00b0 bfea42478c519f54 3fdc73ba0e8ffc60 bfe7310227e59484 3fef7f864347a868 3fee9cb95bcddf18 bfeb10623ce59950 3ff43041e06e258a 3ff3b7a3db51112c bffd6828f187f5b4 bfecf8a47cbe527c 3fe5e82375445604 3febe5bfc7977c30 bfe2445a94680860 bff6f4a5f115685a bfe8412bba373044 3ffa8b22d03b502c 3fff79f0d445a07e 3fe08c5ad3cf2268 bff9a3d10bf2a072 3fd7f7247bdd8aa0 3fe8046050995150 3ff87d2b0930085c 3ffba4107f8bdbb4 bff82937f2ceaab6 bff442f79133acea bff2197b975fedb6 bfe1a2d2e9df9b1c 3ff323325a676c72 bfc59c787bfc45a0 bff5999d22831ca6 bfe3d7a9bc6152e0 3fbd648b976a6700 bfd08749edf7de50 bf98002327c90800 bff4a8d7fbb74d92 bff66d54cdf2ba4e 3fe3813a4f10e774 3ff94afc5c016986 3fd246e58e2fbc40 bfe2807848a0973c bfa5cb1be2d1a7c0 3fd17ba3c979d288 3ff9b6e3e66704ea 3ff5a91d86dcb9de 3fee0f3a37a75fe0 bfcdbb9d39c314a0 3fe310c9de6ba9f8 bff15848e2df4658 3feed55703734a20 bfe4365a1d7fec3c bff6d3b5f87fd81c bfec2c61a6115d38 bff0743abd1022d4 bfeba1542f062d0c bffd48ce47e18826 3fdb4b00bdaeb900 bff87fcd1a97bce6 3febe56956fb1c70 3ff0162f84c98f46 3ff39bd930b83dd6 bff4d9285fb38e56 bfead9bc0a81c8ac bfffa1b87e72af72 bfeef3a0b5431518 bfe6be5eac5a555c 3fe7119a0bb4c584 3ffc788065128e58 3fdc57909669f750 bff83efbc5e4cbe4 bff0229654805906 3fe5ce35310a6a28 bfed1cca60de70a4 3ff87493b78b2216 bff87bf1ad59a93e bff0154bc3b8ba62 3ffdf2e9c26ae434 bfef4e1bff98fd1c bfec7a7f0fd9504c bfdd9c6f117c8b08 bfe33f58915817d8 bffce3bbde4cfab4 bfe123c5f8f57c10 bff42adfed0c220a 3fc8da946f67e330 bf9a72e458b90900 bfd9a71997dd1e18 3fed68ea6196fb18 bfec4e76c0533198 bffcb5fd6dd5dca0 bfdcd7aebfbd9e78 bfffbd6d90e93be2 bfe20a9c21dc4d0c 3ffaf969248139cc 3ffba2b82c2f8d5a bfd5a58347376748 3fb5c525388a5da0 3ff4eec784d3e1f2 3ff547bbf201ec70 bfe489fd2cf715cc bfff47aef2f8c6b0 bffcabcc18e58c12 bff98ccbf38043e6 bfd257cd9e491ab8 bffc095658acda1c bfe48c2410ac2b08 3ffadf3a95de4e4e 3ffe2d95ae9c7b52
out float64 - : bfbf480bbc18a6f2
case float64/n1000
tol 0
in x float64 1000 : bfe5d82a734608f0 3ff90c768a5d16b6 bff2103189550ca2 bffbaf592fc9893e 3fea37ad06db5010 3fffe6c05b7d9714 bffaa56982c17b40 bff281fd5a9384a4 bfefab91100a355c 3fefc7eb1711148c 3ffc6a070d14a21e 3ff94b8073fa5b64 3ff2b528d896d658 bff5a06618d64b14 bff2f931d07d240a bfd9a2d297b09100 3ff085f370a714d8 bfe040e8fbfb5478 3fd6e5a60d02ac08 bfdb430a3ad66ef8 bfe23ead45329f74 3ffd1707db488d10 bfcf4913fc26c820 3fe6ef43a7361a10 3fe99e2ee6e2796c 3fd611e99dd7a528 3fcb1d8dac1f9bf0 bff62ee4d6ce63bc bfe05936c97c18f0 3fe8d6fa92d0cc68 3fd64b50f80037a8 3fe3edee210e18e4 3f919ac690c1e480 bfec712169df516c 3ff99aaba4728c78 bfe8ebf1086e1ed0 3ff649992766c36c bfc562a36ab893a0 bff542ed0c252a6a bffed5f09ad7785c 3ffc5577aa0f57dc bff9055cc139dd06 3ff85b3c604e3ddc bfd1c791409015e0 3fe8c5741198a2a4 3fff1b3b12680422 3ffb36e54e5c5ac6 bfed888d0ff18f24 bffd512d0a9e15b0 bfe709748d3bb3ac 3fd3b2b009dbc5c0 bfe15ae5dbc41000 3fdafa723047c2f0 3fdeba7eef8202e8 bff314cde62dc02c bfe20c150088b694 bffcb7f14f4d68ec 3fbf6f3b3d031b60 bfe6f1d7d1a2c064 bff69dea3899776c bfe73d05c12a987c bfe3fcd34775cb80 3fe5067ccc891008 bff5452e6f2ef5f4 3fe567af65d8c340 bfe4f282ef99987c bffd978fe18b16ea 3ff3111dd719c742 bff7694e26f4c5e8 3fe9b29961735a2c 3fff3e2b53dcb850 3ffa243324976a40 3ff2156b6da2a624 3fdf3327af8a7740 3fd407b18df9c1c8 3fecbebe6f108608 3fb14299231152e0 bfaaf4648a772000 bfed4e752ba75ed4 3ff0bec37d025a68 3fe308ea6e763964 3fa64c1e9a2bfd80 bffa87ec64961d6e bff069c4127d4834 3ffc767912d7cfa8 3fff2dcb433b79ca bfbb1808cee28380 bff770ede9d0089c 3feb79b8a1ac2f90 bff076301bbfb708 bfe202b8fa55bb04 3fde2e17905171e8 bfb118ffa5ec1060 bfb5c8f0a9584b40 bfd35f1c05ce3960 3feae72e16d2a420 bfff7145a1a30342 bff9977a05a09e74 3fc14de9d422cb50 bfcc35476b1859f0 3fe7ac301c9742e4 3ffac5292884a312 3fee13a355ee7edc 3fe3fbe2a984996c bff61571b91b9fd6 3fc15df13920a190 3ff1fb9bd8e94d5c 3ffa2b0e0c166d1e 3ffacbae289bcc74 bff7938a52b7ffe0 bfe1aec779e9e724 3fee65238ed1ca1c 3ff71d45252e73d0 3fe123a36f487d18 3ffc44753b6de2c6 3fef727bb85a9598 3ff30a4712f19128 bfd3156f264e2b78 bfcdd6c0997b0750 3ff42ba6648f062a bffb4f0585450172 3ffbdc84b9c64738 bff0b2b34a86184e 3ffa7bf057ffac26 bff85c3ec48f255c 3fb1093ae43fc900 3fb66872ef361a20 bffba19cd53404a6 bffcf3884964148c bff4389601d658f6 3fecec4689ddeb80 bfd2c9db39f54b10 3ff9df6bf383678a bfe0bb094b630d34 3ff6cf88caebacd6 bff27e3aaeb1c8e6 bfe78a917acc22c0 3fe1cefeaee65a54 3fa64a6459cb4380 3ff1a393596e4b2c 3fdeb0337c5bf410 3ff4b1124eb608aa bffb102e037ea9f8 bff81ce9ab703c38 3f827ccd28daf400 3fb4a39aefa521a0 3fe4dd9a5b452b68 bff12653008c61c2 bff64f63f748ef3a bffc49777b903edc 3ff6b0a99319991e 3ff978b4d44c2e16 3ff0ef029e34253e bfe7176f60f8c64c 3ffbd8ba00eb7b9c 3ff9570ce1336882 bf94479349ce7b80 3fe4b3c624862910 3ff46027aac0c05e 3fee391e18d30378 3ff7b96893057836 3fe7c0eaaf58f5ec bffef0e780f8a71a 3fbbd4713d576060 3ff31c08ec674058 bfd564e53d49f260 3feeb811ab247560 bff2835a9e1253fe bff70f1f50b2e836 bff3ff1e855e5b92 bfee652672f18810 bfc42d366ab9ff00 bfe62fc6712361bc bffea616c3a4bc34 bff013de9e480f6a bff9723f14eb5b4e 3fdbea98e84c9420 3ffd06e8348ff784 3fddcbb9239e0d78 bfe1fd5695880dc8 3ff04e40899a742c bfb1ef9e26567740 bfe825ff916b9064 3fe25bdc994e2d64 3ff67b2269a6ddf0 3fd209d7c61663f8 bffd9fd459d8cdc2 3fff929c2da248ee 3fb33b1f490e3ba0 3fe4ff621a5a3450 3fff7af7b4b30064 bffe363aab072522 3fe958dedcc25080 3ff8bc6911bfd0cc 3ff818cc908c1200 bffba04c2c879040 bfc77f2f5964ba60 3ff3fac2b9d4e1a0 3ff7f2440f55d3da 3ff19a8dad30dc5e bff6ae4c68ab8eb2 bfe5f822bc8c3d2c bffe0c12e04c5cf6 3ff17a66af44d4c2 3ffbf7bd6754f642 3fcd33c7b9a68f50 bfffe6dbea6999c0 bffc338166ec3fda 3ff3ed0657335b72 bfc4539b60396860 bfebf8b5e9e609b0 3ff583f876355c30 3fe9a987f64c02d4 bfe0fc85874b00d4 3fe75125b12ad464 3fe9fb2ad023e560 bff1c0b3600eb7c4 bffcb347c16678ae bff889df5bed5392 bfd2b2d466f025c8 bfd38da707876aa8 3ffc8779945d4cbe 3fe5b4603f5c49f8 3ff2597881e03e2e bfc956beb71fb030 3ff0491a168b0850 3fe7259e3553a94c bfe142ec2859beac bfe134c5aeeb157c bfdd1a4b7f3bdce8 bfdcdf41d1598008 3fec593796b24718 3fda28648394fb80 3ff445fcbab42036 3fc4941d4a79fed0 3ffed8838c4a334e bff8cbe38cf57b78 bffd79faf58f1a52 3ffc21bc62a7da96 3fd0603e1946abf0 3fcce2696a714150 bfbe262badbfac40 3ff8f841d37111b0 3feb6710aa8ee7ac 3ffb69d733120262 3ffb659681288aec bfffe3b7bac9b346 3fd21d82c47419a8 bff8b7b709b8a032 bfe8b2cc094ad1f0 3fc142483a0708b0 3fffea9651a82f3e 3ff4c54a82f434e8 3ff4c4d76a1a57c0 3fcfdb1a50e14420 3ff247adb89dbc86 3ff0109cfaadbac4 bfe3018709fcdfac 3ff855c91d290200 3ff7db2412cb94c8 bfe20297ff7f81ec 3ff6347c83ddec40 3fe80d41662d71a4 bff6710e86df9ef2 3fe489b2a7605bcc bffb1f71ef302398 3ff50b18ccc0ca68 bfe41db5873eccd0 3fd60b9091dfd4c8 3fe0964257600e84 bfc6a568295c2d20 bfea7c420fce2644 bfe6a8783a5aaad4 3ff02aebcfff72f6 bfd0a9acb2863800 bf562df8f812e800 3fd558216db7a740 bfca065cbd3ea340 3ffa82837dec3a42 bff2af3524ea87c0 bfff3cc349a999ae 3ffdb9a1658e568a bfe397d63a36a7b0 bff2270dd92850b2 3ff90eedbc64f22c bff6328f8c9a85e4 bfeb274c77741b18 3ff93944518edf52 bfde267763d1db60 3ffee28d785f9e92 bfe11c921bfe2b78 bfffa39c3cadde48 3fffab4769739730 3fe32fa454f958f8 3ffbcdf88daa539c 3ffe53b2acb57924 bfec688b1f273488 3fed5d0c6afe2c2c bfff81a91af2d24e 3fd8ae8929237d10 bfff8a50e8d4f554 bfa8c512eb1c1d00 3ff1939339a8956c 3fe903e9888bd074 bff74fb8145c7984 bfd4410a92993ba8 3fdbe4d10416bad0 3fe68e8686845704 3fd2817394bca408 3fe62b92f7c868cc 3ffa1082b4cb7db4 3fe0c6739ee00c7c 3ff9b0637e487442 3fe5f88dd09daa6c 3fd59b190d0817d0 3feba5647b775468 bfe8a5067a1a30c8 bffa256b6869315a 3ff748fa3026ba54 3f6130a8c72ad000 bff5a10ebd882b6a bff94e968590e1ba 3ff1088a88dd90a0 3ff6fd11fa218d52 3ff6c81b28746a22 3fd83a23aa1f7c10 bfef59a1cec254ac 3ffca3170ff836a6 bffcb07e7df6f960 3fe6cc94fee515a8 3fd9299328fca9a0 bff5f6aec87d0d52 bffdbdf34e3850e4 bfffbe026f1bf85e 3fe8611e10193750 3ffa357f41b9637a 3ffbd808b292701c 3ffbede521346bda bfb8a9d9995d9780 3ff6159f3ed3dbfc 3ff85b45283a02ca bff174047c5c6a14 3fe27967ecbc80c8 3ff41fbf5f24d3ac bfd052b2eef2aec8 bfb93aa92dc8a760 3ffb03b3c4369946 3feead5daa9203ec bff336fd1c04776a 3fe860d251d65dcc 3ff1c5fb876dc778 bff39a10893cbe4e bff0f919e5b42dba bfedfbf17fd27da0 bffd45d491a2110a bfd576804ba5f3d0 bff5a3b8993d6968 bffa9dd75632a586 3fd94aea44fc5a78 bfc57339ae65f9d0 3ffd8360d1feb06e 3ff0cd9d9059eb8e 3fec52a13e069c90 3fd22c46724625a8 bfff1c2e18584046 bff089b6b44d5b5e 3fe9c7c21db48de4 3fee8c1153102dbc bfd9f6f0ecce22e8 bffb47ede71a23e6 bfe9f14c6aecc1a8 3ffecd7ea14930ba 3fe90304988e5da4 bf82a0721cf82f00 bfe92b31295676b8 3ff03f133d2dc002 bfd0e6a7741099c8 bffb5daecdec5da4 bffe1fdf92289fda bfd38d0aa8edb730 3ff7fcd43cd9c96a bff545ddde6789b8 3ff485b4950fb834 3fe302b1e718ccc0 3f934b8c6bb01180 bf9f131a9429ec80 bfc2e473dcf2b2b0 bfeb7bcd2afb891c bfc296063472d2c0 bffdbb5b0a2f135e bff15aa5091191fe 3ffd2b64cc5b44de 3fdf37264fdb0cb8 3fe069a665220778 3ffd779d532717ca bff9e5c1ccdfaa1c 3ff36b4d066dc3b8 3ff68f294a4986c8 3fe4c8c2341d819c bffc7ed9b3b648d4 3ffe11190fb99448 bfe3b9f84fb153ec 3fc945375e170320 bff074a3837101b0 3fe83830800511d0 bff95fed039825b6 3fe63ccd4d9391e8 3ff1e0be59837964 bfeeaa6f8020f898 bffe6fa5a1b29a7a bfecd2dfa823cafc 3ffa5f112d797868 bfe4f73b3216fe44 bff50e767264a5c0 bfe88d341ca304fc bff85b3ca6087be6 3ff8f6db0e4acbcc bfe0da73ee976c78 3ffa7c80a50959ba 3fd328a58c7256f0 bff2f67f1fafd7a8 bffe2bd188c7fd56 bfcf749011d6b990 bfde6bed05c73fd8 bfe03cee9b04c708 3fe281f9e970f494 bfdd94c5ca25f318 bff3c648e9795890 bfe3852c2aa88e2c bfcbd10d5d614880 3ff3f84a75c34596 bff54e7c1e523c5a bfd122689efdfc28 3ff1a89dc3b2a6c8 3fa72ab1c7c42380 3ff38fdc61170638 bff78276cad4a6e2 bf940aa42349ea00 3ff321c04d227000 bfe732f696b6318c 3ffc0c8d0e97b2f6 3ffd5b91b8e106d8 3ffcd93980e1dc5a 3fe05b941c5219b4 3fd9e15c179cab10 3ff757f34f35ad5c 3ffc8256c9c3e5a6 bfdc632560beff20 bfdaaf664b07c868 bfebf5ac39ce0414 3feee40d88f5f87c bfe0b7e60a99c934 3fe440822f0c0fcc bff3f706a8fa9ff6 bffce51abbbfde7e bff4b935e8078690 bfe6597740044338 3fe48c44d9e013f8 3ffde3278511340e bfd2dc6e4784c878 bfc13f6aab5e41b0 bfaeabd895e06300 bfdec517d157fcf8 bfd5ce3ae021a480 bff069a18b609384 bff56668f5b2fc9a 3fe7710323e80128 bff05f83fad1f9c8 3fdea75da47153d0 bfc5cd05dbd56a20 bff2d6666bda8768 3fe189bde27ab860 bff21f9add5fedc0 3ff484f01e7f6a8c bffc68162328fd6c 3fd00efcdb3d2fd8 bff068473b7e86ae 3ff228cfc9a7f5ee bff2a6233ca2e4d4 3ff23f072e2055c2 3fde28efacc12b10 3ff083e79842e304 bffb663612b0b4c4 bff8a00b340e407c bfecadd8daeec904 bfff5fa5b6f0bd5c 3ff577d9c88fc162 3ffa8697a309e9c0 bfda4451488adc78 3fe867afb7b1a860 bfff30fe8cac1d12 3feac70b6a115280 3ff6a8403624ceea bffa11970936ff72 bfe3f4f3dfd27450 bff7aaf0ab22e190 bff007e5eada4e02 3fe6dfed0e961398 3feec26e4a5b9970 3fe67fd7f652a890 3ffb42956b167fc2 bfe4f58b331f8418 bff68db840f2a162 3fd7d9f8f76466f0 bfe7bbf650de6500 3feac5298f0c9ad0 3fe46435ecc9377c 3f865cd35ce70a00 3fe9c43824717338 bfdcc47a40801a38 bfd26129e64ce6c0 bff9cabcc4fd15fe 3ff9e72438f4c956 bfea3d9f65007c58 3fd53eab945fa828 bfe93dca7f582cb0 bffd8c22aae512ac bfec83f5595ccd1c 3fefde48c4b9d3e4 bfb3e5b3f7173c00 bfe50f8e9385459c 3ffc1dd84afc74e4 3f93b5b41a7ac000 3fe4ff632d9a06f0 bff89167318df37a bff5f4879fc85a34 bff8d2594368ecf6 3feb46b1eb91fd00 bfed99f548c64d18 bffba74e0bd68d8e 3ff165c02480f392 3fa3b0a75ca98680 bfe52a580a65541c 3fcad6272ef11670 3fc0716eab62d2a0 3ff2429ea70a3124 bffabfc4d6ab881e bffb116f6b29777a bfd69a80c187d990 3ffff43ed6ac9432 bff1cafa8b2246b4 3fed4986ef860c18 3fd9f02b63fbe070 bff2a7ecf48ee160 3f9d030e76362880 bff3413697b054d4 bffc0fe241dcd2e6 3ff1016620f54bb2 bfc8e428c6999df0 bfff0c5ce8146f3c bfeb6562ea6f05ec 3ffc00f4b2392188 bffd0442c1dc25ec bffb1d54a6b8f15c 3fda503f0304b2f0 3ff5aefd5d6a1874 3ffdceaabb0f2386 3fe209640e489b30 3ff5905f6755df9a bfe7e5a965f07240 3fe04b91bd141dc0 bfef038516075240 bffc80d734145b5a 3ffc3690b987bb90 3ff2c001e1f2a89c 3fe1ae9e5ab71c78 3ff930661bff5240 3ff5d60eee8777fe bffd33cd0600de10 bfe35c3b88f97648 3fe077b186bbb8fc bfc4dc285f01c9b0 bfe79773dba91ab4 3ff981db89f799dc 3fd29a858e5a8b10 bff4e414efe41662 bffa04a0aa3fc9e6 3fc948a83114d810 3fdc2da516df0be8 bff2847e6441f50c bffbf6776fe3cd00 3feeec75d6c81da8 bfff0cd5a5734d1a 3fc33a1a0e98e000 bff70cd7bb342e8c 3fca2613ea04d990 bfff4a99d7581d8e bff51db3756acb04 3fc87d3f1db044b0 3ff0f4187556fc0c 3fea986a0b31c6e8 3ffa71bfc57ce940 bff7bac75abeb55c 3fc526c3be38d370 bfc0a52d1c098570 bffd6bcb38c6c57c bff6f8224addb198 bfeabc45c565d9c8 3fd9e742b49f9930 3fe97651597e1774 bff9ad018fbb886e 3ff3b3caa8d636da bfe09fad9c92ce2c 3ff916ffbdb315cc 3faefac98b69c100 bfcd3bc15f40de60 bff16cb4e62b288a 3ffcacf7caed6d8a 3ff545b130203610 3fdb22022884d060 3ff3b74ec7b4805c 3ffdf9429aea321c bfeee27b80010344 bfdd48a8da209f18 3ffba3a4f6e0bd26 bfd2a6ab0789e650 3fc3a7004cd08ca0 3fa3106916f4f500 3ff6b0a317202e2a bff1e04e3aa50c20 bfe7abc91e785a20 bfd383fe18cd8eb0 bff1c03799914232 bfdead4c497e4090 3fda265bbf6fbb88 bff5e6f6de99cff6 3fdd278c78c0e190 bff4cb7c060e3c12 3fec9ef0b33983e4 3fcb4a19c1b63f50 bffb8ee73236550c bfa8dcfd028e3a00 3ffa25f4f60a80c2 3ff13c841d6f2a68 3ff4b6ac8668561c bfd89930014bf5c0 3fdb884f82815440 bfd1ab6e5c414670 bfe4804029d27ce0 bfef37277cc12390 bff57c738e66f9f0 3fe23d01013f3730 bff209a39c49121e bfcb9429c79387a0 3fc1e27fe7807b10 bfdf2253ec95b580 3ff49c21c70733b4 bfd599af717ff968 bfcf97d399b54fd0 3ff2bfdeb1e18d24 bff3cd6e3902d23e bfe6401879889f88 bff76b35077359f6 bff802b1f5f0c27e 3ff576f34e1ceef0 3fea80945245fb68 3fec3611f209a9c8 bfe0c3473d6dd9ac bfff02cd43e4f34c bff2dd5aa1f950e4 bfcbce9458a62d50 bff89c343a11bde6 3fc869c356d3bed0 3fc42c6b3fa56050 bffa8d2440a32fc6 bfea61fd1f285edc bfee5ddda6660834 3fdd939d543a3960 bff8c6dec758366e bfa99ee8fe19ff40 bfea6b0e49f1bd48 3ff08d05c5da8c6c bff74c86b3ab759c bff9a17e0565b492 bff31b5d825d1f74 bff444fdf07aa4c2 3fcbf2b2aecc3440 3fdc59b9b8e23c88 3ffd096a6dd9658e 3ffb28835c27087a 3ffc38884c0ab0e4 3fd717381eedc8c8 bfe8ecc647c9546c 3fab66253bc6ef40 bfd004951efabcd8 3ffe388a817897ae bffcca4aaa83bae2 3ff01d1e570e0cea 3ff1af729bd3f022 bfff7be910fb80fc 3ff2ae4ad1eb50d6 bffac1efd2e343bc 3fc6a761c28b6570 bfb389a5e287d8e0 3fe72c18b4f12b2c bff3c2ae94b98e82 3fe5870205b43008 3fd2a9e54f582660 bffaa7da5190ac02 3fa73e630fbabe40 3ff73d408b123eea 3fdafa407b9452b0 bff3af5aafbc6d7a bfd034a3ae571c40 3fcede936a12d860 bfa374b6581ce100 bfdc8925cd68fe78 bfc12114b1b357d0 3ffc54309956097c 3fbd4e87e297a4a0 3fdb097a6b12c290 3fff18ed7b1c92e4 bfeb8b25a76c1db8 3fe079efbb9025d8 bffcb9756fe32b08 3ffb853d1d3f57e0 bffe82cb797d32d4 3ffc630111fff65e bfeadbaff6bd398c 3ff54e88a328b23c 3fa6da6add668d40 bff4f106db680376 bff921b46600afbc bff0d9443b14b654 3ff6b28bbaf176b0 bff50af7a1f24ec2 3ff768977bb0471e bffe6e1401dbcfcc bff1fe58a13f3dec 3fe2d31538543768 bfff3e8b8cc32efe 3ffe9146596d033a 3fd77434d4be9788 3ff46e1e14564eba 3fe902599f74bf7c bfe46af25c24688c bff8e35c267f7ca8 3fc5cf2fc7090d90 bfe92fe28fccf750 3ff136d4f33637da bf9855df91b62400 3fdc19df51314db8 bff9749938b52430 3ff2e95af16d45d0 bfdcf8a994df77a0 3ff547e2b6707d8c bffe76c6cd822cd0 3ffcd0626e747d78 bfdf60622199ec30 3fe8dd87a7507e98 bfef6df68abca700 3fea0033715b7b28 3ff29e0f2a0cae2c 3fd6595c26a5b740 3ff3503f90411ac8 3fa4d2dcf93ee200 3ff571d1f1351f50 3fe4866399ec9c5c bff192639070f7f2 bff6564230bbd856 3fefde19df4646d8 3ffd3a4cd9de691c bfffb2bad4f84d62 3ff344615ce2b1be 3fff237a100a5d52 3ffc1ed1c840a1d4 3fdbdffb6416bc78 bfef39c9d9935020 bffc91ae98afe1ea bfd2fbf6ce93c520 bfe4c02f4310fa74 3ffdc3d956b20d4a bfeb09acd88f74ac bfee70d9c6f8a124 bffb993c1455658e 3ffe4f51e4a2e342 bfe17738df53ae9c bff5d6a930f53f12 bff46c168df01cfc bff6261f65635112 3f9bb205191b9200 bff0c365ae5e59f0 bfd912b9b3fd98e8 3ffbb8611e208c26 bfec89359515b110 3fe3347b0e37e3b0 bffdd4e10b222404 bff55f0b1c7ea8b0 bffdf860e0bca92a bfd7bbde6dc4e1d8 bfff968cc0679a5e bfc7b7f74bdaf990 bff1b0e28d0661aa bfda9320b8ce3c20 bff40bcfbf67f1ae bfe9517864722180 bfa3a2a22b3e1000 bffcde3596676774 bff6ba4056821116 3fde815c9ea192b0 3fd1f7cc779a55c0 bfff580be91ab40e 3fdc8b9faca50640 3fb72e55115049e0 3fea430769645ba8 3ff3680d6c9a438c 3fdec5517a9cf8e0 bff2561eb389fcf0 bfecad2c611abda0 bfc3725cbb9abd60 3fc5c3be2cf13bd0 3fec1f558e70ea4c 3ffa426caa782286 3feb66e12282dd0c bffe5816d644b200 bff595e8b05fc804 3fe334c81d80b83c bff05be73130907e 3ff1afb1063edeec 3ff071574638f802 bffd31e91143cf02 3fedfd6e805fa140 3ff1f93862329028 bfb684833d87d9e0 bffdac7977a425f8 bfca944cf7e47590 bff5e347ef74086a 3ff4912d04cf914c bfe8db43b866ce5c 3ff08499b2f0a53c bfd317c699ed5fa8 3fd4bac303b634e0 3fa387428e9fd6c0 bfe3ab393807b50c bfd256be89580858 3fab6e0b05780f40 3fd7747778b96820 bfece754415f4e40 3ff50f57b2baf2ac bffc9b495f072aa4 3ff3d31167f1b484 3ff1476b469d3cbc 3fc18eda4371f4a0 3ff82644d379fa10 bffe83ef9425db56 bfda7325f87f8000 3fd6c859984b9328 3fc00472e670ac60 bfe1f6def9b3f368 bfe37c67349fd608 3feadbc839fcd284 3ff643478c393d42 bfe1a2b6a7d67844 bff65488ac2fa75c 3ff915db237725f4 3ff6873cfb01faea 3fdca236b2f28b98 bff86223fda0c7cc bfdcbd4fb946e190 3fe3112544dd2558 bfe4d28193314c24 3ff5f3b08c20906c bffc0acd19a6596c 3ff0bd713fb7ac82 bffc54ab69e54582 bff56b542f285a80 bfee5d2160d634b0 bfaa6a0aea8a3440 3fe3f527f50e1af0 3ff3530193dfee42 bffed05e4152cf1a 3feeaf376fded454 bff691f7afc37760 bfb6ef7b95a1a140 3ffa261ae925aeca 3fe790de483f47f0 3ffb74fce817702a bfd76a5237ddadb8 3f74b554248a0c00 3fe39fec22f69de8 3ff7deec3f5f4422 3ff0990333fa8d8c 3fff4dd10730b142 bfebfb68598a7c98 3fe194fef1d7e4cc 3ff42945e1420d30 3ff2cae66cd29142 3fe5cd09a3b90448 bff7f3d4abf66e84 3fd8bcb21d5d12e0 bff0e844300f4904 3ff3cdcea4f0fbda 3fef80451d8451b4 bff1ed1916870702 bfdf530914d20c38 3fe641978e88f9d4 bff89f0e5c436f02 bfeb9461f919558c 3feb81362e5db4f0 3fe46b824e9eec84 3fe089ab117e06d0 3ff99a29c10763d0 bfd10335b68e4790 bfae4f22ec9e7680 3ff5ae74d2458fb2 3ff933890da8a8ca bfe6dcb1eecba350 3ff097052d37d6cc 3ffcf2f7237f5d08 bfb25e1d525095e0 bfd8cb8a58dd4d18 3fe5c7d9250295c4 3ff1a01fedaf3356 bff0602583a888aa 3ffac2c2e1adc5b2 bffb36f70b477bd6 3fe5a93e6b029084 bf9550cd22c6d600 bff90280ef34ba80 bfe841cd79eaf5e0 bfddef387515d3a8 bfd7c0e9d4daa458 bff65b037d0fc97e 3ff874c85d11132e 3ff0e58b09443a42 3ffe650c34f7e618 bff8df49dd8310c8 bfeef565e92b6560 3fffd1be4dd58eba 3ff72fd710741ff0 3ff1b92fe3d4951c bfd19fc1119614f0 3fe85d8cfc113b88 bfb99bde630b39c0 bffd37b9a9454e0c bfdfd4ec29386ab0 bfd85a2a5bfe84a0 bfc040cd95b61c30 bffe45109358c6e6 3ffb9a8cd00c7b22 3ff465b5f2a13492 bff23d1bb30cb002 bff801292d064eec bff128c7461c9ae0 bffc723bac195492 3fc40e1a5483d1c0 3fe643dda16312c4 3fe82d6bae8a5dc4 bff579a3fd08c5a8 3fc2bed8ede47290 3fec60276fd52000 bffd46199104c9d6 3ffe90f5212b2424 bff81dd98494160c bfe03c8da6aa4fa0 3ffcbffec32ecc62 bffafc51de45d6da 3ffddcda3e0ee26a 3fe08538e1761e70 3ff2af6a1d6c43d4 3fff35c67d057c7e 3fed44061e3a104c 3ff1b0eddfad4ab0 bfde02be3a864a10 bff9c08b159d4fd2 bfec8cb3db695714 3ff817290df47e8e bfba5e22d7da7080 3fe432605c7a297c 3ffc29f7e91d6446 bf6643e8bf418400 3ff6a12887c9a594 bfee3f73e690fe04 3ff9aaaf54b08d22 bfdeeb2756ae94b8 bffb5cb34e118e48 3ffef014583155fe bf8c3a3395e92c00 bfce07ca5a161fb0 3fd2f3ee633cad58 3ffc0fe8ff0dd69e bffa30077d6afe4c bfc335b8354199c0 bfd0156e42671e18 bffcd793eb772f9c 3fa4c2fc6012c300 3ffa84f152683a40 bfffbc299aee29bc bff9750abed5a514 3fb0b3731e83f880 bfa78e71e3b34440 bfe4ef7760fd08c4 3ff17516d092705a bfe78adf83ba1960 3feb0eb79c7ba474 3fe1feb5ede80648 3ff26615dd1f6996 3ff4bc6d2d4f1560 bfc56879c88ea7d0 bfe05081ab4c4cf4
out float64 - : 3f77fa2e546311ec
case float64/special
tol 0
in x float64 14 : 4004000000000000 8000000000000000 0000000000000000 7ff8000000000000 bff8000000000000 7ff0000000000000 4004000000000000 fff0000000000000 0000000000000000 8000000000000000 7ff8000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out float64 - : 7ff8000000000000
case float64/zeros
tol 0
in x float64 10 : 4004000000000000 8000000000000000 0000000000000000 bff8000000000000 4004000000000000 0000000000000000 8000000000000000 3f50624dd2f1a9fc bff8000000000000 401c000000000000
out float64 - : 3feccd9e83e425ae
case float64/minus-zeros
tol 0
in x float64 2 : 8000000000000000 8000000000000000
out float64 - : 0000000000000000
case float64/zeros-both
tol 0
in x float64 5 : 0000000000000000 8000000000000000 0000000000000000 8000000000000000 8000000000000000
out float64 - : 0000000000000000
case float64/3x4-all
tol 0
in x float64 3,4 : bff282e2e5bebd98 bf91b7227e8ddf00 bff69811c1b0323e bfd8978256f55410 3ff3b6afd8088b52 bfdf25fb6c01a990 3ffacf38ed2934fe bff7bcd11cce3776 3fd6a69437161808 bfe015e7acc001d8 bfecd97ea9b6e404 bff11317a0c29210
arg axis none
out float64 - : bfd62314e7fe9ef4
case float64/3x4-axis0
tol 0
in x float64 3,4 : bff282e2e5bebd98 bf91b7227e8ddf00 bff69811c1b0323e bfd8978256f55410 3ff3b6afd8088b52 bfdf25fb6c01a990 3ffacf38ed2934fe bff7bcd11cce3776 3fd6a69437161808 bfe015e7acc001d8 bfecd97ea9b6e404 bff11317a0c29210
arg axis int 0
out float64 4 : 3fc24e85557e34a0 bfd579bef9ce2e65 bfcb3995c3b128b0 bfef4e86378969b1
case float64/3x4-axis1
tol 0
in x float64 3,4 : bff282e2e5bebd98 bf91b7227e8ddf00 bff69811c1b0323e bfd8978256f55410 3ff3b6afd8088b52 bfdf25fb6c01a990 3ffacf38ed2934fe bff7bcd11cce3776 3fd6a69437161808 bfe015e7acc001d8 bfecd97ea9b6e404 bff11317a0c29210
arg axis int 1
out float64 3 : bfe7c3d8e3933e2b 3fcdff319ac63cec bfe0f092df1c3f7e
case float64/3x4-axis-1
tol 0
in x float64 3,4 : bff282e2e5bebd98 bf91b7227e8ddf00 bff69811c1b0323e bfd8978256f55410 3ff3b6afd8088b52 bfdf25fb6c01a990 3ffacf38ed2934fe bff7bcd11cce3776 3fd6a69437161808 bfe015e7acc001d8 bfecd97ea9b6e404 bff11317a0c29210
arg axis int -1
out float64 3 : bfe7c3d8e3933e2b 3fcdff319ac63cec bfe0f092df1c3f7e
case float64/3x4-axis-2
tol 0
in x float64 3,4 : bff282e2e5bebd98 bf91b7227e8ddf00 bff69811c1b0323e bfd8978256f55410 3ff3b6afd8088b52 bfdf25fb6c01a990 3ffacf38ed2934fe bff7bcd11cce3776 3fd6a69437161808 bfe015e7acc001d8 bfecd97ea9b6e404 bff11317a0c29210
arg axis int -2
out float64 4 : 3fc24e85557e34a0 bfd579bef9ce2e65 bfcb3995c3b128b0 bfef4e86378969b1
case float64/3x4-axes0+1
tol 0
in x float64 3,4 : bff282e2e5bebd98 bf91b7227e8ddf00 bff69811c1b0323e bfd8978256f55410 3ff3b6afd8088b52 bfdf25fb6c01a990 3ffacf38ed2934fe bff7bcd11cce3776 3fd6a69437161808 bfe015e7acc001d8 bfecd97ea9b6e404 bff11317a0c29210
arg axis ints 0,1
out float64 - : bfd62314e7fe9ef4
case float64/3x4-axes1+0
tol 0
in x float64 3,4 : bff282e2e5bebd98 bf91b7227e8ddf00 bff69811c1b0323e bfd8978256f55410 3ff3b6afd8088b52 bfdf25fb6c01a990 3ffacf38ed2934fe bff7bcd11cce3776 3fd6a69437161808 bfe015e7acc001d8 bfecd97ea9b6e404 bff11317a0c29210
arg axis ints 1,0
out float64 - : bfd62314e7fe9ef4
case float64/2x3x4-all
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis none
out float64 - : 3f6533fa4a01e1d5
case float64/2x3x4-axis0
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis int 0
out float64 3,4 : bfd343205353e404 bfe236300eddf184 3fec47385675e6ea 3fed14343ec8d1d2 3ff1d2673d06e815 3fb837bf97c83f20 bfd591407f6d3664 3fbb688a15c72090 bfceebf4dbbbf388 bffab4417814cb1a 3fdd89eea4116734 bfdaedd678700024
case float64/2x3x4-axis1
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis int 1
out float64 2,4 : bfe335ed7a6af0f7 bff4ea3fcf65806d 3fd3df688651ec20 bfb99f13088892eb 3fef6618e0b8dc7b bfbf2fe89f4aa2eb 3fd72556b00e12f8 3fdfcae7c92f1728
case float64/2x3x4-axis2
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis int 2
out float64 2,3 : 3fbb4082e97f6b18 bfe97b8c1a19adb4 bfe2a778ac6cca46 3fd6b38ba256fa70 3ff491d3e90f1f16 bfd68682b86e4b02
case float64/2x3x4-axes0+2
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis ints 0,2
out float64 3 : 3fcd83ac5cb6d536 3fcf5037700920f0 bfddeaba08a3efc7
case float64/2x3x4-axes1+2
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis ints 1,2
out float64 2 : bfdb274d9b8f070f 3fdb7c1d84b70e95
case float64/2x3x4-axes0+1
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis ints 0,1
out float64 4 : 3fc86056cc9bd708 bfe6dd3e595a2a9c 3fd5825f9b2fff8c 3fc96323070cf26d
case float64/2x3x4-axes0+1+2
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis ints 0,1,2
out float64 - : 3f6533fa4a01e1d5
case float64/2x3x4-axes
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis ints -
out float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
case float64/2x3x4-axis1-keepdims
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : bfe335ed7a6af0f7 bff4ea3fcf65806d 3fd3df688651ec20 bfb99f13088892eb 3fef6618e0b8dc7b bfbf2fe89f4aa2eb 3fd72556b00e12f8 3fdfcae7c92f1728
case float64/2x3x4-all-keepdims
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg keepdims bool 1
out float64 1,1,1 : 3f6533fa4a01e1d5
case float64/2x3x4-axes-keepdims
tol 0
in x float64 2,3,4 : bffe1bbafe6d33e6 bfeda57f3d7b1028 3fff8464ec7c824e 3ff43a366b0e1472 3fd48a0695a92488 bff86d3b0f93c762 bfd37333ea985278 bffacf91cf63c88a bfcebd56f4ebf570 bff77ec4bfdf31d2 bfe780131a31f930 3fbc787d2bc188c0 3ff47a2ad4c341e4 bfcb1b8381034b80 bfc9e964b034db20 3fe1b3fba7757ac0 3ffe824cd4a38708 3ffb7433028ccf46 bfd7af4d14421a50 3ffe3ca3121cac9c bfcf1a92c28bf1a0 bffde9be304a6462 3ffa8500df21b032 bfee7ce61de8313c
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : 3fcd83ac5cb6d536 3fcf5037700920f0 bfddeaba08a3efc7
case float64/3x1-all
tol 0
in x float64 3,1 : bfd32999a8049938 bfea0023e674c080 3fde46ce4a006138
arg axis none
out float64 - : bfcb420cc7492600
case float64/3x1-axis0
tol 0
in x float64 3,1 : bfd32999a8049938 bfea0023e674c080 3fde46ce4a006138
arg axis int 0
out float64 1 : bfcb420cc7492600
case float64/3x1-axis1
tol 0
in x float64 3,1 : bfd32999a8049938 bfea0023e674c080 3fde46ce4a006138
arg axis int 1
out float64 3 : bfd32999a8049938 bfea0023e674c080 3fde46ce4a006138
case float64/2x0x3-all
tol 0
in x float64 2,0,3 :
arg axis none
out float64 - : fff8000000000000
case float64/2x0x3-axis0
tol 0
in x float64 2,0,3 :
arg axis int 0
out float64 0,3 :
case float64/2x0x3-axis1
tol 0
in x float64 2,0,3 :
arg axis int 1
out float64 2,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case float64/2x0x3-axis2
tol 0
in x float64 2,0,3 :
arg axis int 2
out float64 2,0 :
case float64/2x0x3-axis1-keepdims
tol 0
in x float64 2,0,3 :
arg axis int 1
arg keepdims bool 1
out float64 2,1,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case float64/2x0x3-all-keepdims
tol 0
in x float64 2,0,3 :
arg keepdims bool 1
out float64 1,1,1 : fff8000000000000
case float64/2x0x3-axes-keepdims
tol 0
in x float64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out float64 1,0,1 :
case float64/scalar-all
tol 0
in x float64 - : bff4fab3e1d66a1e
arg axis none
out float64 - : bff4fab3e1d66a1e
case float64/3x9x20-whole-all
tol 0
in x float64 3,9,20 : bffd7476d3252ca4 3ff19f30dfba011a bff7b9b98d90d3b6 bffd60042d024786 3fd3011c0e30dd10 3fe0eabbfdf73ea8 bff6c7fea4dfe4fc bfe4090c30d8018c bffc9ee6ceea6c6e bfff1dffe3c0c9d6 bffeffb80766cd8a bffb0df0c45c7f40 3fe17b83e958dee8 3feace43db5701f0 bfecd39f773f1ee4 3ffaf5982187f49c 3fe24d62522c1e18 bff5276b010791d6 bfb075047d2d8280 3ffd18f0e461a024 3fea648ef8f599e4 bff5f21c5a5b33ea 3ffe504e3183ef74 3ff8c0aa8e9f3eea 3fcb04126cd5a040 bff2d6f58374408e bfffefd1f3241e6e 3fd379fe2c7514a0 3fe03fb61d3da9f4 bff6ed4f9fbcdee0 3ff054a91a0e1030 3ffdcb0fcdc545e4 3ff12fa304889ec6 3fea788ec7cf8020 3fe5dc3095b29bc0 3f8807988b023c00 3ff135b5907e377e bffcd683fb4837ca bffb7f83f25f6b4a 3fd803f4daa230b0 3ffb520b02cfffa8 3fdecca7c77a17f8 3ff87e8d09fb327a 3fcb8867d9dcde30 bffa34e5a487ae34 3ff473ffb77fd63e 3ff93015a0f6bef6 bfabe2eafb3809c0 3fc30536d63396c0 bffcce4efc87ade8 bffb59c48d21db28 3ffda4c445db8406 3fe892e7857c2380 bff1bccab7d5eace 3ffd3b823ba050f0 bfba63ee8d2696e0 3ff3a2eda1cb3f86 bfe0fcd8b7638d70 bfeda9101b64e068 bff98049680510c2 3febe3d7c1f60c88 3fc011dc1e5116f0 bff88d404c755428 3ff5837a60e36e12 3fc10c2165b09210 bff8530b28f197cc bffb6a652eb75932 bfeb7c8b476c4308 bff70b379b91622e bfd867beeffe7c18 bfea875c4c3979fc 3ffa52d3b25fe5ae bfee141a1b26850c bfbfd81716418540 3ff442f29fb46b2a 3fb3d0b91ba53ce0 3ffc5d00b4ad50d0 bfd9b8724a41fe30 bff42b096cb786ac bff8c743fedadc20 bfd962ae68c3f2c8 bfedea218ef61d20 3ff1c30927f48128 3ff7deb774463ab8 bfbd6cdca7f91300 3fbd7d4abb045f00 bffcfcc6dfc4f362 bff916a5a3d10e74 bffc1a1eee21b134 bfb09a6cd34c21a0 3fddb2823cc9be10 bfe081b7eb2e2b10 bfea230f77d49c88 bff1bd407f05e22a bfee770366e17648 3ff1631b6a081674 3ffeee9edc9ea99c 3fed3ee25fa002d4 bfd288ef4522fe80 3ff6b614806dcd7c 3ff9255bdbb1843a 3ff9064231d85d72 bfea8cac462e6dd4 3fdecc85cba25e10 3fe4f8069e055148 3fde1514074bf218 3ff0c1ecb6019f4a bff00470d5380a68 bfd3859acf18f800 bff555698e150b74 3feaf2cda3b4eff4 bfeec2709f574c38 3fc8d17f6b2b9670 bfcd298f6d21f650 3fb0cfb226ec4ee0 bffee8c52692bb08 3ff8e84a02a7b48c bff314e6c5d850bc bfb45d8b8149c1c0 bfe1a8064397516c bffe4311c5b2929a 3ffdcc152aa1a1cc 3ff106f9ac3ce8c6 3ff70debda95312a bff1f395cd5ad6ba bffbc1ea3a05e580 bff276630d06dd1c bff140a655a5c608 bff059a833435024 bffa4589f33518fc 3ff90037edea21f4 3ff7b25fcc81b900 bffb8dd4b19affd0 bfdd62b9bf5f5d70 3ff671bc96d4f29c bffe75b02634bc3c 3ffa8ba9c264d88e bfffee7af08925dc 3ff73fd7b137e5fa 3ffe9bc426260188 3fd6b9f8b554b620 3fe8b14c9383213c bff434351a283522 3fdf2c10126779f8 bfffbb377e8ab34c 3fa60901acacdac0 3fe0d6dcbe054740 bfe85f360b9f41a4 bff44652861b0916 bfef71c0ed834ef8 3fee740462151a60 bfff3515d272c2a0 bff77d054b0ed8f2 3fde4090218c8df8 bfd4382a36e015d8 3fe1f1e833f37b48 3ff67aa858656c88 3ff549d341cfd300 bff54e4c6c99f78a 3ff632de97298c5e bfe4a77fd819b57c 3fba519631c31ba0 bfcb971253113030 bffefdb36220a7fc bfff106644ceeb5a 3fc15f864bf0d0f0 3ff8bef05fd54d98 bff138d0d728a0ac 3fd837cf04b9d318 bfffdda6522e34a8 3ffcd3ee79296e46 3fdbe99ac4125698 bffc2bb1947f074c 3ffe22ebd0a2aad2 3ff242ea9d0932fa 3ff5aa47398a241a 3ffa98f8863050ea 3ff97a984a57251e bfe5c64f82bdb1d4 bff00929e1c01b16 3ff11dc6f479b97a bff6f1a676057344 3fa49a76be718540 bfe8530f14fb16c4 3ff6d76f03187baa bfdf026b46fded40 3ff91b934d5075ea bfc6c590112b1ae0 bfd0da425efccdb8 3ff17319ba2fec2c 3ff671f9ef147478 bff2be3da8cf7a6e bfee4a66b9aa8f10 3fe396ed37959c10 bff23dae0df645e4 bfe3c05a9a7a131c 3ff83c5b19eb52ac bffd866d1a4ef548 3fe4fcbcf61eb6bc bfff313d342ec27e bfb43997f99ddca0 3ff8d63ffea9919a bff5498592a15782 3fc89fdb65e629a0 bfb1701e44f6e200 3fe487be5414d134 bff48d5e209af73c 3fd19c4c628ea9f8 bffff06224bcbfae bffd43303b2e91c6 bff74afae313b7ce 3ff0c67b0f4f27f6 bff7a8a70573b7b2 3fee78e241697438 3ff001a945ac8c22 bff340f17c9e6342 3ff24d9442302356 3ff39caa3fa40a86 3ff4776fbd57618a 3fe155e54fdb9074 3fdc1182e1fc1888 3ffd93ef4c988698 3ffd8264811359a2 3fff99aa51deb2aa 3fef7fddc2eaa014 bfcb644d1139e280 bffe040c1920b9ae bfc6673e56528e60 3ff67fe6f59c76f8 3fe6a8c1a71d555c bff629e1d43ac804 3fdeb8b7e92c2630 3ff646d89d7bbd86 bff67a1d61061f64 bfecffe57b86b16c bff4a6603604bbb0 bfdf615146eaa900 3ffba71292134f90 3faa105b34b7a7c0 3ff5fcd650e18a9c bfcb7081c0182e00 3fe0943629e71764 3ff2de937c63d31a 3feb0f4ad2ecfe1c bff16fd54a29723c bff8c173ae55d052 3fff289c8e61f9d6 bff053e0def2a516 3f6795fd3cdc2400 3fc120c4c54073a0 bffe8ceac0cdeb8a 3fec75ad48147138 3ff2a353f9baabf0 bfe8a68cdd41eba4 bfe1d7f4f399a97c 3ff7d47d7206aa18 bffc097e529f7a00 bfcecc547e0f34c0 3ff5f61299b1bfc4 3ff63551c92f6c7e bffdaacd175cac08 3ffb93ff3629e048 3ffc14e21abf4b4a bffbaaeb1f948cce 3ff4e3d3a9e513da 3ff77f3324450394 3ff1974a5c0da410 bfe714de0049c780 3fe0f43927edde30 bfc4f53a8eaf81d0 3ff6ecc06c978cbe 3ff63957b09cda36 3fd6c5f4c3e9f930 bff3b32b922b8698 3ff139af633e7386 bfe9bacbc8255250 3ffd772c663ba766 bfca91f518bbcfe0 3fde87b64e670f00 3ffde76ff7e1cddc 3fffcfec0e27b4dc 3fc5d823c2626020 3fdc81530a63fe10 3fe75bb96abace48 3fcee2abf0b710a0 3feab50a9d28509c 3fe5e85d90ff0770 bffa8ffa66cbd75a 3fac45da2ca9a240 bfda2ce6a4fee118 3fd3486a144cada8 bffd82aec6e40e8c bfe37fd25b17a61c bff612fedb519632 bfe5a695fea207ec bff656b1ea5c2288 bffdfb264d716d62 3ffdcb3d94e3514e bff9bc4a0b4a2b02 3fff16f4aec7b0dc 3ffac1f40651c35e 3fecefac29b16b68 3ff11e5f9157b72c bfd6a09ce3d4c338 bff4759ac8f401ec 3fe2131a29efe3d0 3ff151d63b1f98e6 bff1e48be07d208a bfe9ea1ef798f38c bff24578705f58f0 3ffba5f3304263d4 3ffa7a3056ed2c72 bff038012781ca3a bfeeab2145e2d6ec bffe4b6088be0ab0 bfe695da1c8d1b90 3fd5ca66edf2e758 3fe68a71d895b22c bfd40315e0d5b4e8 bfed8ba820305c80 3feead04d8339494 3ffca335053630c8 3ff3efb4d2f0a1b8 3fd748a34ff54730 3ffe1261b1821204 3fe200643aef3f84 bfffb53b8005cf52 3ffb9adcc9d62442 bffd9c3b2a3d7bb8 bffdd6e04ab44636 bfe701eadafe17a4 3ff37f822a4e21a8 3ffee010c8d59ebc 3ffa5816292e487a bfe836ff2a3fc3d0 bfff21ef527762c8 3fe14071376188d4 3ffdb5e0c315a6c8 3fddaffee475c7b0 3fa0e531ab9b9f40 bfdabff21e016220 bffffbb5ec88e176 3fcd67df5268e9f0 3ff1d3b1394dca4e 3fee540ae8df0034 3fec4adda26a508c bffa80a237414cf8 bff56ebcfa3f985a bfcb7b31d58d3980 bff09f1860e9a434 bff8c12bed63e4c0 3f96af3f917ec780 bfa29671839004c0 3fecf4a511938b3c 3ff252ae5b3dfb80 3fff6293b65e52bc bffe13d2b8509b16 bfe71d39248a5098 3fe1c37f267e765c bffadc6263515d74 bff16f9bcd242490 3ff812e13e0e5632 bfe76981495d0200 bff5f9a64c94c886 3fd1ca243c3835a0 3fa6a6852e85e980 3fe5ea0a55c009ec 3ff6562706f5ade0 3ff01026b624e5da bfb8099a4c1e1ce0 bff5dc25a43b7a56 3fffc4fee2b41492 3fd6f8e2b1774280 bfe48deb8039c3d4 bff37f2cc2b8b168 3ff958e49881f2ea bffa8287468d0d02 3fb5a0efd42d9920 3fe9f9c04be1a340 bfe7c1e202343ecc 3ffcac85f56bc340 3fd87afa18cf4838 bff0e1e4b2f5e61e bff67eff4f3ac376 bff1dcae76015338 3fe5e3c055e2de40 3ff43a65a2685084 bfd051f9ce2057e0 bffcccbdae9f5b48 3fc24518fb8cf2c0 bfe03326cd65b0f4 bffcc8e76defd034 bff7660b5f333124 3fffa860f26191ba bffaff604c80ad1c 3ff7a964836418e4 3ff508489066ecf0 bfe6cce40a0525d4 3fd759b3a54ba210 bff8197d67016718 3fb7fcdf2d7aa080 bfff918cbcb27bea 3fb4df7257d80680 3fe1e6bb3118ceb0 3fecbceedbb4ef44 bffb70d088cdbfba bff6a35f7853290a bfffbd927f834af2 bfdc9e947e1ab840 3ffdd7badf6e4394 bfd2f40a9ffb4578 bff3f67ada6f7dec bffce073d216278a bfdccbe70aa3c210 bfe856c5b21fd264 bffbbf5158e11f72 bff4f39e1f063aec bfe054888483e7e0 3fa21ddc4d046240 3ffd2ef95bc54a08 3fbc7d177735b2e0 3ff80eac5da13fde 3fda992411c23470 3fff70978cb1532e 3fe034c09f503808 bfdabb68640fd7f0 3ff5a98d6bf99958 3ff1eb48f9715f36 bff0297fd8b9ebf4 bfd5f913966a30d8 bfe71837eab4dc1c 3ff9a5195b050c82 3fef0ea7a72f51bc bff23bccfdf79cdc 3fd726491ae50580 bff0e0e25434f9b6 bfed6514b3b09f94 3fd6b9ec763a3358 3fd914cbb6852fb8 3fd271c0dc9b2e90 3ff4190e7ea86e9a 3ffb4abb9ba6b3b4 3ff2b3ba5b9dfe0c bff7c79af75a59a4 bff60db21c794258 bfcb3837452c81b0 3ffc3a98e4164088 bfd7ebe9210d41d8 3ff82b9f62a47b8c bff4c4e20fd3c144 3ff90ff0c0937148 3ff46175073e8b74 3fee142582f14ae8 3fcaf9c902655990 bfc8ff8a2f249f20 bfdcad4c1910e9f8 bfb9ebc99cd04d60 bff7f0991d9f02fa bff18ffde069aa60 3fe76b1a2aee2e24 bff457442cf5c8dc 3ff509cdf05058be 3ff5e38dce3b5dc8 bfc09ee669ed56f0 3fb780bc0c6e89a0 bff6f19d436c0d54 3ffda50105ae758c bff80a05348bfd8e bff71c94d7c34040 bfe42bd6a0d2ada0 bff453eaa46c4e02 3fdcc22d7e564780 3fefe23c9fa5b92c bff667007cbb0c5c 3fc702dd30d2d260 bfcf18ccb3c6f740 3fe9c4724683133c 3fa4946ceae362c0 3ff4927ee51deb62 bfd1f8f5d30a1788 bffb52eaf892e148 3ff755e8b18eafe2 3fcbb9ea7b9a9ac0 3fd9df6a3765b910 bfe64ff44514c854 3feb7d2ab748f3ec bfe2c6aede55c220 3ffaca0e4ea70cc6 bff92b489535bbd2 3ff01e11667368be bfd5e6872a9b60b0 3ff1f8dec15d66b8 bff5a0113624e002 bfe0428a62549990 3fc502aaf2cf7180 bfef57b2a18e981c 3fed11f0ed070f94 3ffcf1fc4a19f274 3fd35ea5807e41c8 3fe4d4f4f9bddbb4 3ffe2b4535f363ec bfe0374469ede804 3ff68751628121e8 bfde922e65d907d0 3fee8e4fd8adc064 bfe5b6daa6bd8714 3fe6bc7bdcf64310 3fd669896d4e7f40 3ff558ecccdb1856 bff151d8a1ac6740 bf860a2f46d8ac00 3feab43dc2a3c738 bfd26751418446a0 3fc60385211f14f0 bfe91d58aacf3c98 3febcd2828eb9d8c 3fe68ea893ff7e74 bfee64f6c7f039ac 3ff3be3304258c6c bfcf74d574223b40 bff8400a8a894d86 3ff8a70f8c3f75c8 bffb37fab3091ee6 3fc2f650d0b6c1e0 3fde9f19b511efd0 3ff4c2001da8970e 3ff3306b9e55afa2 3fbd886a12eb7d40 3febc0bfab41e734 3fa9c9d0469d5880 3ff6288e9169effa bf97f06d76741700 bfed46b424f7d180 bff5d11e561b8eb2 bffe237493797944 bff8f012897d6172 bffe1012b41290d6 3fbb35f0d716be40 bf9d9da123d41280 3ffd2c774170c324
arg view str whole
arg axis none
out float64 - : 3f64bc16e9ad0efe
case float64/3x9x20-whole-axis0
tol 0
in x float64 3,9,20 : bffd7476d3252ca4 3ff19f30dfba011a bff7b9b98d90d3b6 bffd60042d024786 3fd3011c0e30dd10 3fe0eabbfdf73ea8 bff6c7fea4dfe4fc bfe4090c30d8018c bffc9ee6ceea6c6e bfff1dffe3c0c9d6 bffeffb80766cd8a bffb0df0c45c7f40 3fe17b83e958dee8 3feace43db5701f0 bfecd39f773f1ee4 3ffaf5982187f49c 3fe24d62522c1e18 bff5276b010791d6 bfb075047d2d8280 3ffd18f0e461a024 3fea648ef8f599e4 bff5f21c5a5b33ea 3ffe504e3183ef74 3ff8c0aa8e9f3eea 3fcb04126cd5a040 bff2d6f58374408e bfffefd1f3241e6e 3fd379fe2c7514a0 3fe03fb61d3da9f4 bff6ed4f9fbcdee0 3ff054a91a0e1030 3ffdcb0fcdc545e4 3ff12fa304889ec6 3fea788ec7cf8020 3fe5dc3095b29bc0 3f8807988b023c00 3ff135b5907e377e bffcd683fb4837ca bffb7f83f25f6b4a 3fd803f4daa230b0 3ffb520b02cfffa8 3fdecca7c77a17f8 3ff87e8d09fb327a 3fcb8867d9dcde30 bffa34e5a487ae34 3ff473ffb77fd63e 3ff93015a0f6bef6 bfabe2eafb3809c0 3fc30536d63396c0 bffcce4efc87ade8 bffb59c48d21db28 3ffda4c445db8406 3fe892e7857c2380 bff1bccab7d5eace 3ffd3b823ba050f0 bfba63ee8d2696e0 3ff3a2eda1cb3f86 bfe0fcd8b7638d70 bfeda9101b64e068 bff98049680510c2 3febe3d7c1f60c88 3fc011dc1e5116f0 bff88d404c755428 3ff5837a60e36e12 3fc10c2165b09210 bff8530b28f197cc bffb6a652eb75932 bfeb7c8b476c4308 bff70b379b91622e bfd867beeffe7c18 bfea875c4c3979fc 3ffa52d3b25fe5ae bfee141a1b26850c bfbfd81716418540 3ff442f29fb46b2a 3fb3d0b91ba53ce0 3ffc5d00b4ad50d0 bfd9b8724a41fe30 bff42b096cb786ac bff8c743fedadc20 bfd962ae68c3f2c8 bfedea218ef61d20 3ff1c30927f48128 3ff7deb774463ab8 bfbd6cdca7f91300 3fbd7d4abb045f00 bffcfcc6dfc4f362 bff916a5a3d10e74 bffc1a1eee21b134 bfb09a6cd34c21a0 3fddb2823cc9be10 bfe081b7eb2e2b10 bfea230f77d49c88 bff1bd407f05e22a bfee770366e17648 3ff1631b6a081674 3ffeee9edc9ea99c 3fed3ee25fa002d4 bfd288ef4522fe80 3ff6b614806dcd7c 3ff9255bdbb1843a 3ff9064231d85d72 bfea8cac462e6dd4 3fdecc85cba25e10 3fe4f8069e055148 3fde1514074bf218 3ff0c1ecb6019f4a bff00470d5380a68 bfd3859acf18f800 bff555698e150b74 3feaf2cda3b4eff4 bfeec2709f574c38 3fc8d17f6b2b9670 bfcd298f6d21f650 3fb0cfb226ec4ee0 bffee8c52692bb08 3ff8e84a02a7b48c bff314e6c5d850bc bfb45d8b8149c1c0 bfe1a8064397516c bffe4311c5b2929a 3ffdcc152aa1a1cc 3ff106f9ac3ce8c6 3ff70debda95312a bff1f395cd5ad6ba bffbc1ea3a05e580 bff276630d06dd1c bff140a655a5c608 bff059a833435024 bffa4589f33518fc 3ff90037edea21f4 3ff7b25fcc81b900 bffb8dd4b19affd0 bfdd62b9bf5f5d70 3ff671bc96d4f29c bffe75b02634bc3c 3ffa8ba9c264d88e bfffee7af08925dc 3ff73fd7b137e5fa 3ffe9bc426260188 3fd6b9f8b554b620 3fe8b14c9383213c bff434351a283522 3fdf2c10126779f8 bfffbb377e8ab34c 3fa60901acacdac0 3fe0d6dcbe054740 bfe85f360b9f41a4 bff44652861b0916 bfef71c0ed834ef8 3fee740462151a60 bfff3515d272c2a0 bff77d054b0ed8f2 3fde4090218c8df8 bfd4382a36e015d8 3fe1f1e833f37b48 3ff67aa858656c88 3ff549d341cfd300 bff54e4c6c99f78a 3ff632de97298c5e bfe4a77fd819b57c 3fba519631c31ba0 bfcb971253113030 bffefdb36220a7fc bfff106644ceeb5a 3fc15f864bf0d0f0 3ff8bef05fd54d98 bff138d0d728a0ac 3fd837cf04b9d318 bfffdda6522e34a8 3ffcd3ee79296e46 3fdbe99ac4125698 bffc2bb1947f074c 3ffe22ebd0a2aad2 3ff242ea9d0932fa 3ff5aa47398a241a 3ffa98f8863050ea 3ff97a984a57251e bfe5c64f82bdb1d4 bff00929e1c01b16 3ff11dc6f479b97a bff6f1a676057344 3fa49a76be718540 bfe8530f14fb16c4 3ff6d76f03187baa bfdf026b46fded40 3ff91b934d5075ea bfc6c590112b1ae0 bfd0da425efccdb8 3ff17319ba2fec2c 3ff671f9ef147478 bff2be3da8cf7a6e bfee4a66b9aa8f10 3fe396ed37959c10 bff23dae0df645e4 bfe3c05a9a7a131c 3ff83c5b19eb52ac bffd866d1a4ef548 3fe4fcbcf61eb6bc bfff313d342ec27e bfb43997f99ddca0 3ff8d63ffea9919a bff5498592a15782 3fc89fdb65e629a0 bfb1701e44f6e200 3fe487be5414d134 bff48d5e209af73c 3fd19c4c628ea9f8 bffff06224bcbfae bffd43303b2e91c6 bff74afae313b7ce 3ff0c67b0f4f27f6 bff7a8a70573b7b2 3fee78e241697438 3ff001a945ac8c22 bff340f17c9e6342 3ff24d9442302356 3ff39caa3fa40a86 3ff4776fbd57618a 3fe155e54fdb9074 3fdc1182e1fc1888 3ffd93ef4c988698 3ffd8264811359a2 3fff99aa51deb2aa 3fef7fddc2eaa014 bfcb644d1139e280 bffe040c1920b9ae bfc6673e56528e60 3ff67fe6f59c76f8 3fe6a8c1a71d555c bff629e1d43ac804 3fdeb8b7e92c2630 3ff646d89d7bbd86 bff67a1d61061f64 bfecffe57b86b16c bff4a6603604bbb0 bfdf615146eaa900 3ffba71292134f90 3faa105b34b7a7c0 3ff5fcd650e18a9c bfcb7081c0182e00 3fe0943629e71764 3ff2de937c63d31a 3feb0f4ad2ecfe1c bff16fd54a29723c bff8c173ae55d052 3fff289c8e61f9d6 bff053e0def2a516 3f6795fd3cdc2400 3fc120c4c54073a0 bffe8ceac0cdeb8a 3fec75ad48147138 3ff2a353f9baabf0 bfe8a68cdd41eba4 bfe1d7f4f399a97c 3ff7d47d7206aa18 bffc097e529f7a00 bfcecc547e0f34c0 3ff5f61299b1bfc4 3ff63551c92f6c7e bffdaacd175cac08 3ffb93ff3629e048 3ffc14e21abf4b4a bffbaaeb1f948cce 3ff4e3d3a9e513da 3ff77f3324450394 3ff1974a5c0da410 bfe714de0049c780 3fe0f43927edde30 bfc4f53a8eaf81d0 3ff6ecc06c978cbe 3ff63957b09cda36 3fd6c5f4c3e9f930 bff3b32b922b8698 3ff139af633e7386 bfe9bacbc8255250 3ffd772c663ba766 bfca91f518bbcfe0 3fde87b64e670f00 3ffde76ff7e1cddc 3fffcfec0e27b4dc 3fc5d823c2626020 3fdc81530a63fe10 3fe75bb96abace48 3fcee2abf0b710a0 3feab50a9d28509c 3fe5e85d90ff0770 bffa8ffa66cbd75a 3fac45da2ca9a240 bfda2ce6a4fee118 3fd3486a144cada8 bffd82aec6e40e8c bfe37fd25b17a61c bff612fedb519632 bfe5a695fea207ec bff656b1ea5c2288 bffdfb264d716d62 3ffdcb3d94e3514e bff9bc4a0b4a2b02 3fff16f4aec7b0dc 3ffac1f40651c35e 3fecefac29b16b68 3ff11e5f9157b72c bfd6a09ce3d4c338 bff4759ac8f401ec 3fe2131a29efe3d0 3ff151d63b1f98e6 bff1e48be07d208a bfe9ea1ef798f38c bff24578705f58f0 3ffba5f3304263d4 3ffa7a3056ed2c72 bff038012781ca3a bfeeab2145e2d6ec bffe4b6088be0ab0 bfe695da1c8d1b90 3fd5ca66edf2e758 3fe68a71d895b22c bfd40315e0d5b4e8 bfed8ba820305c80 3feead04d8339494 3ffca335053630c8 3ff3efb4d2f0a1b8 3fd748a34ff54730 3ffe1261b1821204 3fe200643aef3f84 bfffb53b8005cf52 3ffb9adcc9d62442 bffd9c3b2a3d7bb8 bffdd6e04ab44636 bfe701eadafe17a4 3ff37f822a4e21a8 3ffee010c8d59ebc 3ffa5816292e487a bfe836ff2a3fc3d0 bfff21ef527762c8 3fe14071376188d4 3ffdb5e0c315a6c8 3fddaffee475c7b0 3fa0e531ab9b9f40 bfdabff21e016220 bffffbb5ec88e176 3fcd67df5268e9f0 3ff1d3b1394dca4e 3fee540ae8df0034 3fec4adda26a508c bffa80a237414cf8 bff56ebcfa3f985a bfcb7b31d58d3980 bff09f1860e9a434 bff8c12bed63e4c0 3f96af3f917ec780 bfa29671839004c0 3fecf4a511938b3c 3ff252ae5b3dfb80 3fff6293b65e52bc bffe13d2b8509b16 bfe71d39248a5098 3fe1c37f267e765c bffadc6263515d74 bff16f9bcd242490 3ff812e13e0e5632 bfe76981495d0200 bff5f9a64c94c886 3fd1ca243c3835a0 3fa6a6852e85e980 3fe5ea0a55c009ec 3ff6562706f5ade0 3ff01026b624e5da bfb8099a4c1e1ce0 bff5dc25a43b7a56 3fffc4fee2b41492 3fd6f8e2b1774280 bfe48deb8039c3d4 bff37f2cc2b8b168 3ff958e49881f2ea bffa8287468d0d02 3fb5a0efd42d9920 3fe9f9c04be1a340 bfe7c1e202343ecc 3ffcac85f56bc340 3fd87afa18cf4838 bff0e1e4b2f5e61e bff67eff4f3ac376 bff1dcae76015338 3fe5e3c055e2de40 3ff43a65a2685084 bfd051f9ce2057e0 bffcccbdae9f5b48 3fc24518fb8cf2c0 bfe03326cd65b0f4 bffcc8e76defd034 bff7660b5f333124 3fffa860f26191ba bffaff604c80ad1c 3ff7a964836418e4 3ff508489066ecf0 bfe6cce40a0525d4 3fd759b3a54ba210 bff8197d67016718 3fb7fcdf2d7aa080 bfff918cbcb27bea 3fb4df7257d80680 3fe1e6bb3118ceb0 3fecbceedbb4ef44 bffb70d088cdbfba bff6a35f7853290a bfffbd927f834af2 bfdc9e947e1ab840 3ffdd7badf6e4394 bfd2f40a9ffb4578 bff3f67ada6f7dec bffce073d216278a bfdccbe70aa3c210 bfe856c5b21fd264 bffbbf5158e11f72 bff4f39e1f063aec bfe054888483e7e0 3fa21ddc4d046240 3ffd2ef95bc54a08 3fbc7d177735b2e0 3ff80eac5da13fde 3fda992411c23470 3fff70978cb1532e 3fe034c09f503808 bfdabb68640fd7f0 3ff5a98d6bf99958 3ff1eb48f9715f36 bff0297fd8b9ebf4 bfd5f913966a30d8 bfe71837eab4dc1c 3ff9a5195b050c82 3fef0ea7a72f51bc bff23bccfdf79cdc 3fd726491ae50580 bff0e0e25434f9b6 bfed6514b3b09f94 3fd6b9ec763a3358 3fd914cbb6852fb8 3fd271c0dc9b2e90 3ff4190e7ea86e9a 3ffb4abb9ba6b3b4 3ff2b3ba5b9dfe0c bff7c79af75a59a4 bff60db21c794258 bfcb3837452c81b0 3ffc3a98e4164088 bfd7ebe9210d41d8 3ff82b9f62a47b8c bff4c4e20fd3c144 3ff90ff0c0937148 3ff46175073e8b74 3fee142582f14ae8 3fcaf9c902655990 bfc8ff8a2f249f20 bfdcad4c1910e9f8 bfb9ebc99cd04d60 bff7f0991d9f02fa bff18ffde069aa60 3fe76b1a2aee2e24 bff457442cf5c8dc 3ff509cdf05058be 3ff5e38dce3b5dc8 bfc09ee669ed56f0 3fb780bc0c6e89a0 bff6f19d436c0d54 3ffda50105ae758c bff80a05348bfd8e bff71c94d7c34040 bfe42bd6a0d2ada0 bff453eaa46c4e02 3fdcc22d7e564780 3fefe23c9fa5b92c bff667007cbb0c5c 3fc702dd30d2d260 bfcf18ccb3c6f740 3fe9c4724683133c 3fa4946ceae362c0 3ff4927ee51deb62 bfd1f8f5d30a1788 bffb52eaf892e148 3ff755e8b18eafe2 3fcbb9ea7b9a9ac0 3fd9df6a3765b910 bfe64ff44514c854 3feb7d2ab748f3ec bfe2c6aede55c220 3ffaca0e4ea70cc6 bff92b489535bbd2 3ff01e11667368be bfd5e6872a9b60b0 3ff1f8dec15d66b8 bff5a0113624e002 bfe0428a62549990 3fc502aaf2cf7180 bfef57b2a18e981c 3fed11f0ed070f94 3ffcf1fc4a19f274 3fd35ea5807e41c8 3fe4d4f4f9bddbb4 3ffe2b4535f363ec bfe0374469ede804 3ff68751628121e8 bfde922e65d907d0 3fee8e4fd8adc064 bfe5b6daa6bd8714 3fe6bc7bdcf64310 3fd669896d4e7f40 3ff558ecccdb1856 bff151d8a1ac6740 bf860a2f46d8ac00 3feab43dc2a3c738 bfd26751418446a0 3fc60385211f14f0 bfe91d58aacf3c98 3febcd2828eb9d8c 3fe68ea893ff7e74 bfee64f6c7f039ac 3ff3be3304258c6c bfcf74d574223b40 bff8400a8a894d86 3ff8a70f8c3f75c8 bffb37fab3091ee6 3fc2f650d0b6c1e0 3fde9f19b511efd0 3ff4c2001da8970e 3ff3306b9e55afa2 3fbd886a12eb7d40 3febc0bfab41e734 3fa9c9d0469d5880 3ff6288e9169effa bf97f06d76741700 bfed46b424f7d180 bff5d11e561b8eb2 bffe237493797944 bff8f012897d6172 bffe1012b41290d6 3fbb35f0d716be40 bf9d9da123d41280 3ffd2c774170c324
arg view str whole
arg axis int 0
out float64 9,20 : bfe3d987c7dfba7c 3fd9008f8a59300b bfe73119a83285b3 bff52bbb56b18925 3fe55c2a0e772ae4 3f9e29f1e406f155 3fd1b6226f161d30 3fc9427d210b6f50 bfd65c6b96064d58 bfd439ffbdc3a9f5 bfe44697d309379b bfd2b43f634a86d0 bf8c341f4c813e00 3fd13a2e61cc9173 bff16238d96f823f 3fec498a488893fb 3fc256b7f68b8c90 bff071430a068f2f 3fddefe876e71bc8 bfd2a1a71689ad00 3feb1222a18876f0 3fc807b0715b29fb bfc4f2f58ade25cb 3fbc7378eb5c0380 bfd4c43d664811c0 3fa94868bafba1d5 bfe581dc4b8f2e19 3fbbb06babd9de4b bff189c196e9c1ff bff0a29ee9289b6f bfd4153194f60020 3fd7b62f3edb7cdd bfe3ea0a40143160 3ff40b087cff594d bf54d3a54e6ecd55 3fb882b67f3e8b35 3ff2d930cbb1c297 bfdb806500de5593 bf99789ba46d6fab bfc924241672dc85 3fe7e4267419ca8c 3fbe72ed5ec30395 3ff26fa2e584042c 3fed540dee6f23db 3fb4dd58e42b3280 bfcbc39bde8dba20 bfe24f8ea0536d2c bfe79bb66c1a3e08 3fd7a1364125a500 3fd07d10f3470078 bff2158dadc926d9 3fd725f4879ebf88 3fbe5482f6137e95 bfef9bebe7adfc79 3fab5731888b4b00 bff0aea57d3d6c30 bfc86d6227e46465 3fcd510535a98d15 bfd1eec86cdb6a85 3fe11d042dc12d41 3fd064e6d5e47a43 3fe6e7574ee9f449 3f94a259b2965680 3ff6293d1d03c01b bfc3352ccf735fe5 bff29672fac3ca09 3fe0efd887c2d153 bfd033d20c49df30 bfea1b484e73400b bfc935a017daf76b bff2743c496c5cdd 3ff610ebe5cfb8ef 3fd980ce54fec30b bfe5b30de9531cac 3fd6d60de62bca65 3fc5d711d4200b2b bfd3295ff50df6a3 bfb886401969dc4b 3fc580a046f40d65 3fa5c5400fce8015 bfd5388d9931a2d5 3fea9bc6b18e58f3 3ff583e1df7098d5 bfe26289c1c5c7d1 bfb003969b13fe4b 3fdd4001346a4c68 3fd6717b2b29419d bfec6809f2d0d71c 3fb83df02d33dd00 bfe048cac9e9a265 3ff27870941f2483 3fe6e6a08182e017 3fc47015e6c2394b bfe6b621f5edd3b5 bf9825a1d73cf580 bfac3be5589de215 3ff397af8daf1964 bfd0d9de1688a4bb bfd36b102820ddab 3ff57105d9ece623 3fe86957d3424ad1 3ff043b188d1ab67 3fd4fcbb3cfc332d 3fd71181ceb5c50d 3fd515db67d5ef18 bfa61374cadf0555 3ff31e5ed6ba882f bff634d025854a70 bfe212887c1820c9 bfe94f09afd411b1 bfa5af0de5471beb bfe9223d24a6c1db 3fc8c90d7f214b90 bff00a65c1e5a073 bfc26535e76a61f5 bff30b858d229428 3fc4d3a2413f8215 3fce47f091059f15 bfc129b4fb579f4b 3fd7b0f0204cadb0 bfe48d5b254d2058 3ff6889bfb030275 3fe9130f08aff787 3fdfd22994a1e8d5 bff085b8e848699b bfba897edcdd3360 bfcc150b58306365 bfc6485fbe9f9a20 bff228aac16c81e9 bfe2f34b536b5b74 3fef730637ae73bd 3ff6b724f6eec40d bff5cca25a6b38af bfe48a582d4d0a67 bfbbdc4dbda634c0 bff3242781c0dcb1 3fef04d2a2ee1174 3fc617460f9f0f25 3fdec8fa2182b6ed 3fe180470c9dd617 3ff110174520c93f 3fe5ead0bc0088ed 3fddae6c24621353 3fbfd8b150afa1cb 3fd2286d7f12fe8d bf98e998b57a6980 bfcfc97ddc157070 3fdc07857f22d9ab bfe3066b42539da5 bff4f5ddcbb61c51 3fb2efd76ff45575 3fa185cd0c8d7180 3fadb7a1e43cd6c0 3fe87071e3ce3464 bfe3d024502a591c bfc606686014e650 3fec4178d40ea01d 3fe7de25c09e3df7 3fbf3f77038579a0 3fd90f3c9d582d40 bfeb8284a96455dd bfbe52eff0f13515 bfe1fe960cbec51f bfccc8957ca00e85 bfc5fc465d9d28cb 3fe8b795259290f7 3fd73e4d093795ad bfe88a04cad100cc 3fd5fe91d027ac40 bfefc9a020974965 3fe17ce0be1fa655 3fc28e5a992cabc0 bfeced2a220fa021 3fde6580046bd7a8 3fc130610ccf3890 3fe2bddaeef20e43 bfe65c9deecc9201 3fd4d4790759e0f3 bfaa53f21c9f4040 bfd24c1c04d64733
case float64/3x9x20-whole-axis2
tol 0
in x float64 3,9,20 : bffd7476d3252ca4 3ff19f30dfba011a bff7b9b98d90d3b6 bffd60042d024786 3fd3011c0e30dd10 3fe0eabbfdf73ea8 bff6c7fea4dfe4fc bfe4090c30d8018c bffc9ee6ceea6c6e bfff1dffe3c0c9d6 bffeffb80766cd8a bffb0df0c45c7f40 3fe17b83e958dee8 3feace43db5701f0 bfecd39f773f1ee4 3ffaf5982187f49c 3fe24d62522c1e18 bff5276b010791d6 bfb075047d2d8280 3ffd18f0e461a024 3fea648ef8f599e4 bff5f21c5a5b33ea 3ffe504e3183ef74 3ff8c0aa8e9f3eea 3fcb04126cd5a040 bff2d6f58374408e bfffefd1f3241e6e 3fd379fe2c7514a0 3fe03fb61d3da9f4 bff6ed4f9fbcdee0 3ff054a91a0e1030 3ffdcb0fcdc545e4 3ff12fa304889ec6 3fea788ec7cf8020 3fe5dc3095b29bc0 3f8807988b023c00 3ff135b5907e377e bffcd683fb4837ca bffb7f83f25f6b4a 3fd803f4daa230b0 3ffb520b02cfffa8 3fdecca7c77a17f8 3ff87e8d09fb327a 3fcb8867d9dcde30 bffa34e5a487ae34 3ff473ffb77fd63e 3ff93015a0f6bef6 bfabe2eafb3809c0 3fc30536d63396c0 bffcce4efc87ade8 bffb59c48d21db28 3ffda4c445db8406 3fe892e7857c2380 bff1bccab7d5eace 3ffd3b823ba050f0 bfba63ee8d2696e0 3ff3a2eda1cb3f86 bfe0fcd8b7638d70 bfeda9101b64e068 bff98049680510c2 3febe3d7c1f60c88 3fc011dc1e5116f0 bff88d404c755428 3ff5837a60e36e12 3fc10c2165b09210 bff8530b28f197cc bffb6a652eb75932 bfeb7c8b476c4308 bff70b379b91622e bfd867beeffe7c18 bfea875c4c3979fc 3ffa52d3b25fe5ae bfee141a1b26850c bfbfd81716418540 3ff442f29fb46b2a 3fb3d0b91ba53ce0 3ffc5d00b4ad50d0 bfd9b8724a41fe30 bff42b096cb786ac bff8c743fedadc20 bfd962ae68c3f2c8 bfedea218ef61d20 3ff1c30927f48128 3ff7deb774463ab8 bfbd6cdca7f91300 3fbd7d4abb045f00 bffcfcc6dfc4f362 bff916a5a3d10e74 bffc1a1eee21b134 bfb09a6cd34c21a0 3fddb2823cc9be10 bfe081b7eb2e2b10 bfea230f77d49c88 bff1bd407f05e22a bfee770366e17648 3ff1631b6a081674 3ffeee9edc9ea99c 3fed3ee25fa002d4 bfd288ef4522fe80 3ff6b614806dcd7c 3ff9255bdbb1843a 3ff9064231d85d72 bfea8cac462e6dd4 3fdecc85cba25e10 3fe4f8069e055148 3fde1514074bf218 3ff0c1ecb6019f4a bff00470d5380a68 bfd3859acf18f800 bff555698e150b74 3feaf2cda3b4eff4 bfeec2709f574c38 3fc8d17f6b2b9670 bfcd298f6d21f650 3fb0cfb226ec4ee0 bffee8c52692bb08 3ff8e84a02a7b48c bff314e6c5d850bc bfb45d8b8149c1c0 bfe1a8064397516c bffe4311c5b2929a 3ffdcc152aa1a1cc 3ff106f9ac3ce8c6 3ff70debda95312a bff1f395cd5ad6ba bffbc1ea3a05e580 bff276630d06dd1c bff140a655a5c608 bff059a833435024 bffa4589f33518fc 3ff90037edea21f4 3ff7b25fcc81b900 bffb8dd4b19affd0 bfdd62b9bf5f5d70 3ff671bc96d4f29c bffe75b02634bc3c 3ffa8ba9c264d88e bfffee7af08925dc 3ff73fd7b137e5fa 3ffe9bc426260188 3fd6b9f8b554b620 3fe8b14c9383213c bff434351a283522 3fdf2c10126779f8 bfffbb377e8ab34c 3fa60901acacdac0 3fe0d6dcbe054740 bfe85f360b9f41a4 bff44652861b0916 bfef71c0ed834ef8 3fee740462151a60 bfff3515d272c2a0 bff77d054b0ed8f2 3fde4090218c8df8 bfd4382a36e015d8 3fe1f1e833f37b48 3ff67aa858656c88 3ff549d341cfd300 bff54e4c6c99f78a 3ff632de97298c5e bfe4a77fd819b57c 3fba519631c31ba0 bfcb971253113030 bffefdb36220a7fc bfff106644ceeb5a 3fc15f864bf0d0f0 3ff8bef05fd54d98 bff138d0d728a0ac 3fd837cf04b9d318 bfffdda6522e34a8 3ffcd3ee79296e46 3fdbe99ac4125698 bffc2bb1947f074c 3ffe22ebd0a2aad2 3ff242ea9d0932fa 3ff5aa47398a241a 3ffa98f8863050ea 3ff97a984a57251e bfe5c64f82bdb1d4 bff00929e1c01b16 3ff11dc6f479b97a bff6f1a676057344 3fa49a76be718540 bfe8530f14fb16c4 3ff6d76f03187baa bfdf026b46fded40 3ff91b934d5075ea bfc6c590112b1ae0 bfd0da425efccdb8 3ff17319ba2fec2c 3ff671f9ef147478 bff2be3da8cf7a6e bfee4a66b9aa8f10 3fe396ed37959c10 bff23dae0df645e4 bfe3c05a9a7a131c 3ff83c5b19eb52ac bffd866d1a4ef548 3fe4fcbcf61eb6bc bfff313d342ec27e bfb43997f99ddca0 3ff8d63ffea9919a bff5498592a15782 3fc89fdb65e629a0 bfb1701e44f6e200 3fe487be5414d134 bff48d5e209af73c 3fd19c4c628ea9f8 bffff06224bcbfae bffd43303b2e91c6 bff74afae313b7ce 3ff0c67b0f4f27f6 bff7a8a70573b7b2 3fee78e241697438 3ff001a945ac8c22 bff340f17c9e6342 3ff24d9442302356 3ff39caa3fa40a86 3ff4776fbd57618a 3fe155e54fdb9074 3fdc1182e1fc1888 3ffd93ef4c988698 3ffd8264811359a2 3fff99aa51deb2aa 3fef7fddc2eaa014 bfcb644d1139e280 bffe040c1920b9ae bfc6673e56528e60 3ff67fe6f59c76f8 3fe6a8c1a71d555c bff629e1d43ac804 3fdeb8b7e92c2630 3ff646d89d7bbd86 bff67a1d61061f64 bfecffe57b86b16c bff4a6603604bbb0 bfdf615146eaa900 3ffba71292134f90 3faa105b34b7a7c0 3ff5fcd650e18a9c bfcb7081c0182e00 3fe0943629e71764 3ff2de937c63d31a 3feb0f4ad2ecfe1c bff16fd54a29723c bff8c173ae55d052 3fff289c8e61f9d6 bff053e0def2a516 3f6795fd3cdc2400 3fc120c4c54073a0 bffe8ceac0cdeb8a 3fec75ad48147138 3ff2a353f9baabf0 bfe8a68cdd41eba4 bfe1d7f4f399a97c 3ff7d47d7206aa18 bffc097e529f7a00 bfcecc547e0f34c0 3ff5f61299b1bfc4 3ff63551c92f6c7e bffdaacd175cac08 3ffb93ff3629e048 3ffc14e21abf4b4a bffbaaeb1f948cce 3ff4e3d3a9e513da 3ff77f3324450394 3ff1974a5c0da410 bfe714de0049c780 3fe0f43927edde30 bfc4f53a8eaf81d0 3ff6ecc06c978cbe 3ff63957b09cda36 3fd6c5f4c3e9f930 bff3b32b922b8698 3ff139af633e7386 bfe9bacbc8255250 3ffd772c663ba766 bfca91f518bbcfe0 3fde87b64e670f00 3ffde76ff7e1cddc 3fffcfec0e27b4dc 3fc5d823c2626020 3fdc81530a63fe10 3fe75bb96abace48 3fcee2abf0b710a0 3feab50a9d28509c 3fe5e85d90ff0770 bffa8ffa66cbd75a 3fac45da2ca9a240 bfda2ce6a4fee118 3fd3486a144cada8 bffd82aec6e40e8c bfe37fd25b17a61c bff612fedb519632 bfe5a695fea207ec bff656b1ea5c2288 bffdfb264d716d62 3ffdcb3d94e3514e bff9bc4a0b4a2b02 3fff16f4aec7b0dc 3ffac1f40651c35e 3fecefac29b16b68 3ff11e5f9157b72c bfd6a09ce3d4c338 bff4759ac8f401ec 3fe2131a29efe3d0 3ff151d63b1f98e6 bff1e48be07d208a bfe9ea1ef798f38c bff24578705f58f0 3ffba5f3304263d4 3ffa7a3056ed2c72 bff038012781ca3a bfeeab2145e2d6ec bffe4b6088be0ab0 bfe695da1c8d1b90 3fd5ca66edf2e758 3fe68a71d895b22c bfd40315e0d5b4e8 bfed8ba820305c80 3feead04d8339494 3ffca335053630c8 3ff3efb4d2f0a1b8 3fd748a34ff54730 3ffe1261b1821204 3fe200643aef3f84 bfffb53b8005cf52 3ffb9adcc9d62442 bffd9c3b2a3d7bb8 bffdd6e04ab44636 bfe701eadafe17a4 3ff37f822a4e21a8 3ffee010c8d59ebc 3ffa5816292e487a bfe836ff2a3fc3d0 bfff21ef527762c8 3fe14071376188d4 3ffdb5e0c315a6c8 3fddaffee475c7b0 3fa0e531ab9b9f40 bfdabff21e016220 bffffbb5ec88e176 3fcd67df5268e9f0 3ff1d3b1394dca4e 3fee540ae8df0034 3fec4adda26a508c bffa80a237414cf8 bff56ebcfa3f985a bfcb7b31d58d3980 bff09f1860e9a434 bff8c12bed63e4c0 3f96af3f917ec780 bfa29671839004c0 3fecf4a511938b3c 3ff252ae5b3dfb80 3fff6293b65e52bc bffe13d2b8509b16 bfe71d39248a5098 3fe1c37f267e765c bffadc6263515d74 bff16f9bcd242490 3ff812e13e0e5632 bfe76981495d0200 bff5f9a64c94c886 3fd1ca243c3835a0 3fa6a6852e85e980 3fe5ea0a55c009ec 3ff6562706f5ade0 3ff01026b624e5da bfb8099a4c1e1ce0 bff5dc25a43b7a56 3fffc4fee2b41492 3fd6f8e2b1774280 bfe48deb8039c3d4 bff37f2cc2b8b168 3ff958e49881f2ea bffa8287468d0d02 3fb5a0efd42d9920 3fe9f9c04be1a340 bfe7c1e202343ecc 3ffcac85f56bc340 3fd87afa18cf4838 bff0e1e4b2f5e61e bff67eff4f3ac376 bff1dcae76015338 3fe5e3c055e2de40 3ff43a65a2685084 bfd051f9ce2057e0 bffcccbdae9f5b48 3fc24518fb8cf2c0 bfe03326cd65b0f4 bffcc8e76defd034 bff7660b5f333124 3fffa860f26191ba bffaff604c80ad1c 3ff7a964836418e4 3ff508489066ecf0 bfe6cce40a0525d4 3fd759b3a54ba210 bff8197d67016718 3fb7fcdf2d7aa080 bfff918cbcb27bea 3fb4df7257d80680 3fe1e6bb3118ceb0 3fecbceedbb4ef44 bffb70d088cdbfba bff6a35f7853290a bfffbd927f834af2 bfdc9e947e1ab840 3ffdd7badf6e4394 bfd2f40a9ffb4578 bff3f67ada6f7dec bffce073d216278a bfdccbe70aa3c210 bfe856c5b21fd264 bffbbf5158e11f72 bff4f39e1f063aec bfe054888483e7e0 3fa21ddc4d046240 3ffd2ef95bc54a08 3fbc7d177735b2e0 3ff80eac5da13fde 3fda992411c23470 3fff70978cb1532e 3fe034c09f503808 bfdabb68640fd7f0 3ff5a98d6bf99958 3ff1eb48f9715f36 bff0297fd8b9ebf4 bfd5f913966a30d8 bfe71837eab4dc1c 3ff9a5195b050c82 3fef0ea7a72f51bc bff23bccfdf79cdc 3fd726491ae50580 bff0e0e25434f9b6 bfed6514b3b09f94 3fd6b9ec763a3358 3fd914cbb6852fb8 3fd271c0dc9b2e90 3ff4190e7ea86e9a 3ffb4abb9ba6b3b4 3ff2b3ba5b9dfe0c bff7c79af75a59a4 bff60db21c794258 bfcb3837452c81b0 3ffc3a98e4164088 bfd7ebe9210d41d8 3ff82b9f62a47b8c bff4c4e20fd3c144 3ff90ff0c0937148 3ff46175073e8b74 3fee142582f14ae8 3fcaf9c902655990 bfc8ff8a2f249f20 bfdcad4c1910e9f8 bfb9ebc99cd04d60 bff7f0991d9f02fa bff18ffde069aa60 3fe76b1a2aee2e24 bff457442cf5c8dc 3ff509cdf05058be 3ff5e38dce3b5dc8 bfc09ee669ed56f0 3fb780bc0c6e89a0 bff6f19d436c0d54 3ffda50105ae758c bff80a05348bfd8e bff71c94d7c34040 bfe42bd6a0d2ada0 bff453eaa46c4e02 3fdcc22d7e564780 3fefe23c9fa5b92c bff667007cbb0c5c 3fc702dd30d2d260 bfcf18ccb3c6f740 3fe9c4724683133c 3fa4946ceae362c0 3ff4927ee51deb62 bfd1f8f5d30a1788 bffb52eaf892e148 3ff755e8b18eafe2 3fcbb9ea7b9a9ac0 3fd9df6a3765b910 bfe64ff44514c854 3feb7d2ab748f3ec bfe2c6aede55c220 3ffaca0e4ea70cc6 bff92b489535bbd2 3ff01e11667368be bfd5e6872a9b60b0 3ff1f8dec15d66b8 bff5a0113624e002 bfe0428a62549990 3fc502aaf2cf7180 bfef57b2a18e981c 3fed11f0ed070f94 3ffcf1fc4a19f274 3fd35ea5807e41c8 3fe4d4f4f9bddbb4 3ffe2b4535f363ec bfe0374469ede804 3ff68751628121e8 bfde922e65d907d0 3fee8e4fd8adc064 bfe5b6daa6bd8714 3fe6bc7bdcf64310 3fd669896d4e7f40 3ff558ecccdb1856 bff151d8a1ac6740 bf860a2f46d8ac00 3feab43dc2a3c738 bfd26751418446a0 3fc60385211f14f0 bfe91d58aacf3c98 3febcd2828eb9d8c 3fe68ea893ff7e74 bfee64f6c7f039ac 3ff3be3304258c6c bfcf74d574223b40 bff8400a8a894d86 3ff8a70f8c3f75c8 bffb37fab3091ee6 3fc2f650d0b6c1e0 3fde9f19b511efd0 3ff4c2001da8970e 3ff3306b9e55afa2 3fbd886a12eb7d40 3febc0bfab41e734 3fa9c9d0469d5880 3ff6288e9169effa bf97f06d76741700 bfed46b424f7d180 bff5d11e561b8eb2 bffe237493797944 bff8f012897d6172 bffe1012b41290d6 3fbb35f0d716be40 bf9d9da123d41280 3ffd2c774170c324
arg view str whole
arg axis int 2
out float64 3,9 : bfde4fc65edd72da 3fc168f2f062996a 3fc4218ad79df914 bfd1035bf18d2706 bfb6fc86a84574d2 3f5bdb092bad20cd bfb823ebf4c16f38 bfc36823b5bb2d3a 3fa4145f81f03bbd bfb20281054a3800 bfa652014ef4183a 3fd4c393f7a44bdf 3fb769f4c67408d2 3fdec2b30332237b bfbc2c73f6caab3a bfa42c78e13de896 3fd6b3d7a1b6edf6 bfce80d2baf408f3 3fa507662581d4b3 bfc8fbfe791d64a5 bfe076b8e117a03f 3fd1168c7872e1b4 3fc9dc7ae7a9675a bfaf4c60c733d880 3fc220ab177a97a1 3fd162f7eea56536 bfb7c554d3c221c3
case float64/3x9x20-transposed-all
tol 0
in x float64 3,9,20 : bffd7476d3252ca4 3ff19f30dfba011a bff7b9b98d90d3b6 bffd60042d024786 3fd3011c0e30dd10 3fe0eabbfdf73ea8 bff6c7fea4dfe4fc bfe4090c30d8018c bffc9ee6ceea6c6e bfff1dffe3c0c9d6 bffeffb80766cd8a bffb0df0c45c7f40 3fe17b83e958dee8 3feace43db5701f0 bfecd39f773f1ee4 3ffaf5982187f49c 3fe24d62522c1e18 bff5276b010791d6 bfb075047d2d8280 3ffd18f0e461a024 3fea648ef8f599e4 bff5f21c5a5b33ea 3ffe504e3183ef74 3ff8c0aa8e9f3eea 3fcb04126cd5a040 bff2d6f58374408e bfffefd1f3241e6e 3fd379fe2c7514a0 3fe03fb61d3da9f4 bff6ed4f9fbcdee0 3ff054a91a0e1030 3ffdcb0fcdc545e4 3ff12fa304889ec6 3fea788ec7cf8020 3fe5dc3095b29bc0 3f8807988b023c00 3ff135b5907e377e bffcd683fb4837ca bffb7f83f25f6b4a 3fd803f4daa230b0 3ffb520b02cfffa8 3fdecca7c77a17f8 3ff87e8d09fb327a 3fcb8867d9dcde30 bffa34e5a487ae34 3ff473ffb77fd63e 3ff93015a0f6bef6 bfabe2eafb3809c0 3fc30536d63396c0 bffcce4efc87ade8 bffb59c48d21db28 3ffda4c445db8406 3fe892e7857c2380 bff1bccab7d5eace 3ffd3b823ba050f0 bfba63ee8d2696e0 3ff3a2eda1cb3f86 bfe0fcd8b7638d70 bfeda9101b64e068 bff98049680510c2 3febe3d7c1f60c88 3fc011dc1e5116f0 bff88d404c755428 3ff5837a60e36e12 3fc10c2165b09210 bff8530b28f197cc bffb6a652eb75932 bfeb7c8b476c4308 bff70b379b91622e bfd867beeffe7c18 bfea875c4c3979fc 3ffa52d3b25fe5ae bfee141a1b26850c bfbfd81716418540 3ff442f29fb46b2a 3fb3d0b91ba53ce0 3ffc5d00b4ad50d0 bfd9b8724a41fe30 bff42b096cb786ac bff8c743fedadc20 bfd962ae68c3f2c8 bfedea218ef61d20 3ff1c30927f48128 3ff7deb774463ab8 bfbd6cdca7f91300 3fbd7d4abb045f00 bffcfcc6dfc4f362 bff916a5a3d10e74 bffc1a1eee21b134 bfb09a6cd34c21a0 3fddb2823cc9be10 bfe081b7eb2e2b10 bfea230f77d49c88 bff1bd407f05e22a bfee770366e17648 3ff1631b6a081674 3ffeee9edc9ea99c 3fed3ee25fa002d4 bfd288ef4522fe80 3ff6b614806dcd7c 3ff9255bdbb1843a 3ff9064231d85d72 bfea8cac462e6dd4 3fdecc85cba25e10 3fe4f8069e055148 3fde1514074bf218 3ff0c1ecb6019f4a bff00470d5380a68 bfd3859acf18f800 bff555698e150b74 3feaf2cda3b4eff4 bfeec2709f574c38 3fc8d17f6b2b9670 bfcd298f6d21f650 3fb0cfb226ec4ee0 bffee8c52692bb08 3ff8e84a02a7b48c bff314e6c5d850bc bfb45d8b8149c1c0 bfe1a8064397516c bffe4311c5b2929a 3ffdcc152aa1a1cc 3ff106f9ac3ce8c6 3ff70debda95312a bff1f395cd5ad6ba bffbc1ea3a05e580 bff276630d06dd1c bff140a655a5c608 bff059a833435024 bffa4589f33518fc 3ff90037edea21f4 3ff7b25fcc81b900 bffb8dd4b19affd0 bfdd62b9bf5f5d70 3ff671bc96d4f29c bffe75b02634bc3c 3ffa8ba9c264d88e bfffee7af08925dc 3ff73fd7b137e5fa 3ffe9bc426260188 3fd6b9f8b554b620 3fe8b14c9383213c bff434351a283522 3fdf2c10126779f8 bfffbb377e8ab34c 3fa60901acacdac0 3fe0d6dcbe054740 bfe85f360b9f41a4 bff44652861b0916 bfef71c0ed834ef8 3fee740462151a60 bfff3515d272c2a0 bff77d054b0ed8f2 3fde4090218c8df8 bfd4382a36e015d8 3fe1f1e833f37b48 3ff67aa858656c88 3ff549d341cfd300 bff54e4c6c99f78a 3ff632de97298c5e bfe4a77fd819b57c 3fba519631c31ba0 bfcb971253113030 bffefdb36220a7fc bfff106644ceeb5a 3fc15f864bf0d0f0 3ff8bef05fd54d98 bff138d0d728a0ac 3fd837cf04b9d318 bfffdda6522e34a8 3ffcd3ee79296e46 3fdbe99ac4125698 bffc2bb1947f074c 3ffe22ebd0a2aad2 3ff242ea9d0932fa 3ff5aa47398a241a 3ffa98f8863050ea 3ff97a984a57251e bfe5c64f82bdb1d4 bff00929e1c01b16 3ff11dc6f479b97a bff6f1a676057344 3fa49a76be718540 bfe8530f14fb16c4 3ff6d76f03187baa bfdf026b46fded40 3ff91b934d5075ea bfc6c590112b1ae0 bfd0da425efccdb8 3ff17319ba2fec2c 3ff671f9ef147478 bff2be3da8cf7a6e bfee4a66b9aa8f10 3fe396ed37959c10 bff23dae0df645e4 bfe3c05a9a7a131c 3ff83c5b19eb52ac bffd866d1a4ef548 3fe4fcbcf61eb6bc bfff313d342ec27e bfb43997f99ddca0 3ff8d63ffea9919a bff5498592a15782 3fc89fdb65e629a0 bfb1701e44f6e200 3fe487be5414d134 bff48d5e209af73c 3fd19c4c628ea9f8 bffff06224bcbfae bffd43303b2e91c6 bff74afae313b7ce 3ff0c67b0f4f27f6 bff7a8a70573b7b2 3fee78e241697438 3ff001a945ac8c22 bff340f17c9e6342 3ff24d9442302356 3ff39caa3fa40a86 3ff4776fbd57618a 3fe155e54fdb9074 3fdc1182e1fc1888 3ffd93ef4c988698 3ffd8264811359a2 3fff99aa51deb2aa 3fef7fddc2eaa014 bfcb644d1139e280 bffe040c1920b9ae bfc6673e56528e60 3ff67fe6f59c76f8 3fe6a8c1a71d555c bff629e1d43ac804 3fdeb8b7e92c2630 3ff646d89d7bbd86 bff67a1d61061f64 bfecffe57b86b16c bff4a6603604bbb0 bfdf615146eaa900 3ffba71292134f90 3faa105b34b7a7c0 3ff5fcd650e18a9c bfcb7081c0182e00 3fe0943629e71764 3ff2de937c63d31a 3feb0f4ad2ecfe1c bff16fd54a29723c bff8c173ae55d052 3fff289c8e61f9d6 bff053e0def2a516 3f6795fd3cdc2400 3fc120c4c54073a0 bffe8ceac0cdeb8a 3fec75ad48147138 3ff2a353f9baabf0 bfe8a68cdd41eba4 bfe1d7f4f399a97c 3ff7d47d7206aa18 bffc097e529f7a00 bfcecc547e0f34c0 3ff5f61299b1bfc4 3ff63551c92f6c7e bffdaacd175cac08 3ffb93ff3629e048 3ffc14e21abf4b4a bffbaaeb1f948cce 3ff4e3d3a9e513da 3ff77f3324450394 3ff1974a5c0da410 bfe714de0049c780 3fe0f43927edde30 bfc4f53a8eaf81d0 3ff6ecc06c978cbe 3ff63957b09cda36 3fd6c5f4c3e9f930 bff3b32b922b8698 3ff139af633e7386 bfe9bacbc8255250 3ffd772c663ba766 bfca91f518bbcfe0 3fde87b64e670f00 3ffde76ff7e1cddc 3fffcfec0e27b4dc 3fc5d823c2626020 3fdc81530a63fe10 3fe75bb96abace48 3fcee2abf0b710a0 3feab50a9d28509c 3fe5e85d90ff0770 bffa8ffa66cbd75a 3fac45da2ca9a240 bfda2ce6a4fee118 3fd3486a144cada8 bffd82aec6e40e8c bfe37fd25b17a61c bff612fedb519632 bfe5a695fea207ec bff656b1ea5c2288 bffdfb264d716d62 3ffdcb3d94e3514e bff9bc4a0b4a2b02 3fff16f4aec7b0dc 3ffac1f40651c35e 3fecefac29b16b68 3ff11e5f9157b72c bfd6a09ce3d4c338 bff4759ac8f401ec 3fe2131a29efe3d0 3ff151d63b1f98e6 bff1e48be07d208a bfe9ea1ef798f38c bff24578705f58f0 3ffba5f3304263d4 3ffa7a3056ed2c72 bff038012781ca3a bfeeab2145e2d6ec bffe4b6088be0ab0 bfe695da1c8d1b90 3fd5ca66edf2e758 3fe68a71d895b22c bfd40315e0d5b4e8 bfed8ba820305c80 3feead04d8339494 3ffca335053630c8 3ff3efb4d2f0a1b8 3fd748a34ff54730 3ffe1261b1821204 3fe200643aef3f84 bfffb53b8005cf52 3ffb9adcc9d62442 bffd9c3b2a3d7bb8 bffdd6e04ab44636 bfe701eadafe17a4 3ff37f822a4e21a8 3ffee010c8d59ebc 3ffa5816292e487a bfe836ff2a3fc3d0 bfff21ef527762c8 3fe14071376188d4 3ffdb5e0c315a6c8 3fddaffee475c7b0 3fa0e531ab9b9f40 bfdabff21e016220 bffffbb5ec88e176 3fcd67df5268e9f0 3ff1d3b1394dca4e 3fee540ae8df0034 3fec4adda26a508c bffa80a237414cf8 bff56ebcfa3f985a bfcb7b31d58d3980 bff09f1860e9a434 bff8c12bed63e4c0 3f96af3f917ec780 bfa29671839004c0 3fecf4a511938b3c 3ff252ae5b3dfb80 3fff6293b65e52bc bffe13d2b8509b16 bfe71d39248a5098 3fe1c37f267e765c bffadc6263515d74 bff16f9bcd242490 3ff812e13e0e5632 bfe76981495d0200 bff5f9a64c94c886 3fd1ca243c3835a0 3fa6a6852e85e980 3fe5ea0a55c009ec 3ff6562706f5ade0 3ff01026b624e5da bfb8099a4c1e1ce0 bff5dc25a43b7a56 3fffc4fee2b41492 3fd6f8e2b1774280 bfe48deb8039c3d4 bff37f2cc2b8b168 3ff958e49881f2ea bffa8287468d0d02 3fb5a0efd42d9920 3fe9f9c04be1a340 bfe7c1e202343ecc 3ffcac85f56bc340 3fd87afa18cf4838 bff0e1e4b2f5e61e bff67eff4f3ac376 bff1dcae76015338 3fe5e3c055e2de40 3ff43a65a2685084 bfd051f9ce2057e0 bffcccbdae9f5b48 3fc24518fb8cf2c0 bfe03326cd65b0f4 bffcc8e76defd034 bff7660b5f333124 3fffa860f26191ba bffaff604c80ad1c 3ff7a964836418e4 3ff508489066ecf0 bfe6cce40a0525d4 3fd759b3a54ba210 bff8197d67016718 3fb7fcdf2d7aa080 bfff918cbcb27bea 3fb4df7257d80680 3fe1e6bb3118ceb0 3fecbceedbb4ef44 bffb70d088cdbfba bff6a35f7853290a bfffbd927f834af2 bfdc9e947e1ab840 3ffdd7badf6e4394 bfd2f40a9ffb4578 bff3f67ada6f7dec bffce073d216278a bfdccbe70aa3c210 bfe856c5b21fd264 bffbbf5158e11f72 bff4f39e1f063aec bfe054888483e7e0 3fa21ddc4d046240 3ffd2ef95bc54a08 3fbc7d177735b2e0 3ff80eac5da13fde 3fda992411c23470 3fff70978cb1532e 3fe034c09f503808 bfdabb68640fd7f0 3ff5a98d6bf99958 3ff1eb48f9715f36 bff0297fd8b9ebf4 bfd5f913966a30d8 bfe71837eab4dc1c 3ff9a5195b050c82 3fef0ea7a72f51bc bff23bccfdf79cdc 3fd726491ae50580 bff0e0e25434f9b6 bfed6514b3b09f94 3fd6b9ec763a3358 3fd914cbb6852fb8 3fd271c0dc9b2e90 3ff4190e7ea86e9a 3ffb4abb9ba6b3b4 3ff2b3ba5b9dfe0c bff7c79af75a59a4 bff60db21c794258 bfcb3837452c81b0 3ffc3a98e4164088 bfd7ebe9210d41d8 3ff82b9f62a47b8c bff4c4e20fd3c144 3ff90ff0c0937148 3ff46175073e8b74 3fee142582f14ae8 3fcaf9c902655990 bfc8ff8a2f249f20 bfdcad4c1910e9f8 bfb9ebc99cd04d60 bff7f0991d9f02fa bff18ffde069aa60 3fe76b1a2aee2e24 bff457442cf5c8dc 3ff509cdf05058be 3ff5e38dce3b5dc8 bfc09ee669ed56f0 3fb780bc0c6e89a0 bff6f19d436c0d54 3ffda50105ae758c bff80a05348bfd8e bff71c94d7c34040 bfe42bd6a0d2ada0 bff453eaa46c4e02 3fdcc22d7e564780 3fefe23c9fa5b92c bff667007cbb0c5c 3fc702dd30d2d260 bfcf18ccb3c6f740 3fe9c4724683133c 3fa4946ceae362c0 3ff4927ee51deb62 bfd1f8f5d30a1788 bffb52eaf892e148 3ff755e8b18eafe2 3fcbb9ea7b9a9ac0 3fd9df6a3765b910 bfe64ff44514c854 3feb7d2ab748f3ec bfe2c6aede55c220 3ffaca0e4ea70cc6 bff92b489535bbd2 3ff01e11667368be bfd5e6872a9b60b0 3ff1f8dec15d66b8 bff5a0113624e002 bfe0428a62549990 3fc502aaf2cf7180 bfef57b2a18e981c 3fed11f0ed070f94 3ffcf1fc4a19f274 3fd35ea5807e41c8 3fe4d4f4f9bddbb4 3ffe2b4535f363ec bfe0374469ede804 3ff68751628121e8 bfde922e65d907d0 3fee8e4fd8adc064 bfe5b6daa6bd8714 3fe6bc7bdcf64310 3fd669896d4e7f40 3ff558ecccdb1856 bff151d8a1ac6740 bf860a2f46d8ac00 3feab43dc2a3c738 bfd26751418446a0 3fc60385211f14f0 bfe91d58aacf3c98 3febcd2828eb9d8c 3fe68ea893ff7e74 bfee64f6c7f039ac 3ff3be3304258c6c bfcf74d574223b40 bff8400a8a894d86 3ff8a70f8c3f75c8 bffb37fab3091ee6 3fc2f650d0b6c1e0 3fde9f19b511efd0 3ff4c2001da8970e 3ff3306b9e55afa2 3fbd886a12eb7d40 3febc0bfab41e734 3fa9c9d0469d5880 3ff6288e9169effa bf97f06d76741700 bfed46b424f7d180 bff5d11e561b8eb2 bffe237493797944 bff8f012897d6172 bffe1012b41290d6 3fbb35f0d716be40 bf9d9da123d41280 3ffd2c774170c324
arg view str transposed
arg axis none
out float64 - : 3f64bc16e9ad0efe
case float64/3x9x20-transposed-axis0
tol 0
in x float64 3,9,20 : bffd7476d3252ca4 3ff19f30dfba011a bff7b9b98d90d3b6 bffd60042d024786 3fd3011c0e30dd10 3fe0eabbfdf73ea8 bff6c7fea4dfe4fc bfe4090c30d8018c bffc9ee6ceea6c6e bfff1dffe3c0c9d6 bffeffb80766cd8a bffb0df0c45c7f40 3fe17b83e958dee8 3feace43db5701f0 bfecd39f773f1ee4 3ffaf5982187f49c 3fe24d62522c1e18 bff5276b010791d6 bfb075047d2d8280 3ffd18f0e461a024 3fea648ef8f599e4 bff5f21c5a5b33ea 3ffe504e3183ef74 3ff8c0aa8e9f3eea 3fcb04126cd5a040 bff2d6f58374408e bfffefd1f3241e6e 3fd379fe2c7514a0 3fe03fb61d3da9f4 bff6ed4f9fbcdee0 3ff054a91a0e1030 3ffdcb0fcdc545e4 3ff12fa304889ec6 3fea788ec7cf8020 3fe5dc3095b29bc0 3f8807988b023c00 3ff135b5907e377e bffcd683fb4837ca bffb7f83f25f6b4a 3fd803f4daa230b0 3ffb520b02cfffa8 3fdecca7c77a17f8 3ff87e8d09fb327a 3fcb8867d9dcde30 bffa34e5a487ae34 3ff473ffb77fd63e 3ff93015a0f6bef6 bfabe2eafb3809c0 3fc30536d63396c0 bffcce4efc87ade8 bffb59c48d21db28 3ffda4c445db8406 3fe892e7857c2380 bff1bccab7d5eace 3ffd3b823ba050f0 bfba63ee8d2696e0 3ff3a2eda1cb3f86 bfe0fcd8b7638d70 bfeda9101b64e068 bff98049680510c2 3febe3d7c1f60c88 3fc011dc1e5116f0 bff88d404c755428 3ff5837a60e36e12 3fc10c2165b09210 bff8530b28f197cc bffb6a652eb75932 bfeb7c8b476c4308 bff70b379b91622e bfd867beeffe7c18 bfea875c4c3979fc 3ffa52d3b25fe5ae bfee141a1b26850c bfbfd81716418540 3ff442f29fb46b2a 3fb3d0b91ba53ce0 3ffc5d00b4ad50d0 bfd9b8724a41fe30 bff42b096cb786ac bff8c743fedadc20 bfd962ae68c3f2c8 bfedea218ef61d20 3ff1c30927f48128 3ff7deb774463ab8 bfbd6cdca7f91300 3fbd7d4abb045f00 bffcfcc6dfc4f362 bff916a5a3d10e74 bffc1a1eee21b134 bfb09a6cd34c21a0 3fddb2823cc9be10 bfe081b7eb2e2b10 bfea230f77d49c88 bff1bd407f05e22a bfee770366e17648 3ff1631b6a081674 3ffeee9edc9ea99c 3fed3ee25fa002d4 bfd288ef4522fe80 3ff6b614806dcd7c 3ff9255bdbb1843a 3ff9064231d85d72 bfea8cac462e6dd4 3fdecc85cba25e10 3fe4f8069e055148 3fde1514074bf218 3ff0c1ecb6019f4a bff00470d5380a68 bfd3859acf18f800 bff555698e150b74 3feaf2cda3b4eff4 bfeec2709f574c38 3fc8d17f6b2b9670 bfcd298f6d21f650 3fb0cfb226ec4ee0 bffee8c52692bb08 3ff8e84a02a7b48c bff314e6c5d850bc bfb45d8b8149c1c0 bfe1a8064397516c bffe4311c5b2929a 3ffdcc152aa1a1cc 3ff106f9ac3ce8c6 3ff70debda95312a bff1f395cd5ad6ba bffbc1ea3a05e580 bff276630d06dd1c bff140a655a5c608 bff059a833435024 bffa4589f33518fc 3ff90037edea21f4 3ff7b25fcc81b900 bffb8dd4b19affd0 bfdd62b9bf5f5d70 3ff671bc96d4f29c bffe75b02634bc3c 3ffa8ba9c264d88e bfffee7af08925dc 3ff73fd7b137e5fa 3ffe9bc426260188 3fd6b9f8b554b620 3fe8b14c9383213c bff434351a283522 3fdf2c10126779f8 bfffbb377e8ab34c 3fa60901acacdac0 3fe0d6dcbe054740 bfe85f360b9f41a4 bff44652861b0916 bfef71c0ed834ef8 3fee740462151a60 bfff3515d272c2a0 bff77d054b0ed8f2 3fde4090218c8df8 bfd4382a36e015d8 3fe1f1e833f37b48 3ff67aa858656c88 3ff549d341cfd300 bff54e4c6c99f78a 3ff632de97298c5e bfe4a77fd819b57c 3fba519631c31ba0 bfcb971253113030 bffefdb36220a7fc bfff106644ceeb5a 3fc15f864bf0d0f0 3ff8bef05fd54d98 bff138d0d728a0ac 3fd837cf04b9d318 bfffdda6522e34a8 3ffcd3ee79296e46 3fdbe99ac4125698 bffc2bb1947f074c 3ffe22ebd0a2aad2 3ff242ea9d0932fa 3ff5aa47398a241a 3ffa98f8863050ea 3ff97a984a57251e bfe5c64f82bdb1d4 bff00929e1c01b16 3ff11dc6f479b97a bff6f1a676057344 3fa49a76be718540 bfe8530f14fb16c4 3ff6d76f03187baa bfdf026b46fded40 3ff91b934d5075ea bfc6c590112b1ae0 bfd0da425efccdb8 3ff17319ba2fec2c 3ff671f9ef147478 bff2be3da8cf7a6e bfee4a66b9aa8f10 3fe396ed37959c10 bff23dae0df645e4 bfe3c05a9a7a131c 3ff83c5b19eb52ac bffd866d1a4ef548 3fe4fcbcf61eb6bc bfff313d342ec27e bfb43997f99ddca0 3ff8d63ffea9919a bff5498592a15782 3fc89fdb65e629a0 bfb1701e44f6e200 3fe487be5414d134 bff48d5e209af73c 3fd19c4c628ea9f8 bffff06224bcbfae bffd43303b2e91c6 bff74afae313b7ce 3ff0c67b0f4f27f6 bff7a8a70573b7b2 3fee78e241697438 3ff001a945ac8c22 bff340f17c9e6342 3ff24d9442302356 3ff39caa3fa40a86 3ff4776fbd57618a 3fe155e54fdb9074 3fdc1182e1fc1888 3ffd93ef4c988698 3ffd8264811359a2 3fff99aa51deb2aa 3fef7fddc2eaa014 bfcb644d1139e280 bffe040c1920b9ae bfc6673e56528e60 3ff67fe6f59c76f8 3fe6a8c1a71d555c bff629e1d43ac804 3fdeb8b7e92c2630 3ff646d89d7bbd86 bff67a1d61061f64 bfecffe57b86b16c bff4a6603604bbb0 bfdf615146eaa900 3ffba71292134f90 3faa105b34b7a7c0 3ff5fcd650e18a9c bfcb7081c0182e00 3fe0943629e71764 3ff2de937c63d31a 3feb0f4ad2ecfe1c bff16fd54a29723c bff8c173ae55d052 3fff289c8e61f9d6 bff053e0def2a516 3f6795fd3cdc2400 3fc120c4c54073a0 bffe8ceac0cdeb8a 3fec75ad48147138 3ff2a353f9baabf0 bfe8a68cdd41eba4 bfe1d7f4f399a97c 3ff7d47d7206aa18 bffc097e529f7a00 bfcecc547e0f34c0 3ff5f61299b1bfc4 3ff63551c92f6c7e bffdaacd175cac08 3ffb93ff3629e048 3ffc14e21abf4b4a bffbaaeb1f948cce 3ff4e3d3a9e513da 3ff77f3324450394 3ff1974a5c0da410 bfe714de0049c780 3fe0f43927edde30 bfc4f53a8eaf81d0 3ff6ecc06c978cbe 3ff63957b09cda36 3fd6c5f4c3e9f930 bff3b32b922b8698 3ff139af633e7386 bfe9bacbc8255250 3ffd772c663ba766 bfca91f518bbcfe0 3fde87b64e670f00 3ffde76ff7e1cddc 3fffcfec0e27b4dc 3fc5d823c2626020 3fdc81530a63fe10 3fe75bb96abace48 3fcee2abf0b710a0 3feab50a9d28509c 3fe5e85d90ff0770 bffa8ffa66cbd75a 3fac45da2ca9a240 bfda2ce6a4fee118 3fd3486a144cada8 bffd82aec6e40e8c bfe37fd25b17a61c bff612fedb519632 bfe5a695fea207ec bff656b1ea5c2288 bffdfb264d716d62 3ffdcb3d94e3514e bff9bc4a0b4a2b02 3fff16f4aec7b0dc 3ffac1f40651c35e 3fecefac29b16b68 3ff11e5f9157b72c bfd6a09ce3d4c338 bff4759ac8f401ec 3fe2131a29efe3d0 3ff151d63b1f98e6 bff1e48be07d208a bfe9ea1ef798f38c bff24578705f58f0 3ffba5f3304263d4 3ffa7a3056ed2c72 bff038012781ca3a bfeeab2145e2d6ec bffe4b6088be0ab0 bfe695da1c8d1b90 3fd5ca66edf2e758 3fe68a71d895b22c bfd40315e0d5b4e8 bfed8ba820305c80 3feead04d8339494 3ffca335053630c8 3ff3efb4d2f0a1b8 3fd748a34ff54730 3ffe1261b1821204 3fe200643aef3f84 bfffb53b8005cf52 3ffb9adcc9d62442 bffd9c3b2a3d7bb8 bffdd6e04ab44636 bfe701eadafe17a4 3ff37f822a4e21a8 3ffee010c8d59ebc 3ffa5816292e487a bfe836ff2a3fc3d0 bfff21ef527762c8 3fe14071376188d4 3ffdb5e0c315a6c8 3fddaffee475c7b0 3fa0e531ab9b9f40 bfdabff21e016220 bffffbb5ec88e176 3fcd67df5268e9f0 3ff1d3b1394dca4e 3fee540ae8df0034 3fec4adda26a508c bffa80a237414cf8 bff56ebcfa3f985a bfcb7b31d58d3980 bff09f1860e9a434 bff8c12bed63e4c0 3f96af3f917ec780 bfa29671839004c0 3fecf4a511938b3c 3ff252ae5b3dfb80 3fff6293b65e52bc bffe13d2b8509b16 bfe71d39248a5098 3fe1c37f267e765c bffadc6263515d74 bff16f9bcd242490 3ff812e13e0e5632 bfe76981495d0200 bff5f9a64c94c886 3fd1ca243c3835a0 3fa6a6852e85e980 3fe5ea0a55c009ec 3ff6562706f5ade0 3ff01026b624e5da bfb8099a4c1e1ce0 bff5dc25a43b7a56 3fffc4fee2b41492 3fd6f8e2b1774280 bfe48deb8039c3d4 bff37f2cc2b8b168 3ff958e49881f2ea bffa8287468d0d02 3fb5a0efd42d9920 3fe9f9c04be1a340 bfe7c1e202343ecc 3ffcac85f56bc340 3fd87afa18cf4838 bff0e1e4b2f5e61e bff67eff4f3ac376 bff1dcae76015338 3fe5e3c055e2de40 3ff43a65a2685084 bfd051f9ce2057e0 bffcccbdae9f5b48 3fc24518fb8cf2c0 bfe03326cd65b0f4 bffcc8e76defd034 bff7660b5f333124 3fffa860f26191ba bffaff604c80ad1c 3ff7a964836418e4 3ff508489066ecf0 bfe6cce40a0525d4 3fd759b3a54ba210 bff8197d67016718 3fb7fcdf2d7aa080 bfff918cbcb27bea 3fb4df7257d80680 3fe1e6bb3118ceb0 3fecbceedbb4ef44 bffb70d088cdbfba bff6a35f7853290a bfffbd927f834af2 bfdc9e947e1ab840 3ffdd7badf6e4394 bfd2f40a9ffb4578 bff3f67ada6f7dec bffce073d216278a bfdccbe70aa3c210 bfe856c5b21fd264 bffbbf5158e11f72 bff4f39e1f063aec bfe054888483e7e0 3fa21ddc4d046240 3ffd2ef95bc54a08 3fbc7d177735b2e0 3ff80eac5da13fde 3fda992411c23470 3fff70978cb1532e 3fe034c09f503808 bfdabb68640fd7f0 3ff5a98d6bf99958 3ff1eb48f9715f36 bff0297fd8b9ebf4 bfd5f913966a30d8 bfe71837eab4dc1c 3ff9a5195b050c82 3fef0ea7a72f51bc bff23bccfdf79cdc 3fd726491ae50580 bff0e0e25434f9b6 bfed6514b3b09f94 3fd6b9ec763a3358 3fd914cbb6852fb8 3fd271c0dc9b2e90 3ff4190e7ea86e9a 3ffb4abb9ba6b3b4 3ff2b3ba5b9dfe0c bff7c79af75a59a4 bff60db21c794258 bfcb3837452c81b0 3ffc3a98e4164088 bfd7ebe9210d41d8 3ff82b9f62a47b8c bff4c4e20fd3c144 3ff90ff0c0937148 3ff46175073e8b74 3fee142582f14ae8 3fcaf9c902655990 bfc8ff8a2f249f20 bfdcad4c1910e9f8 bfb9ebc99cd04d60 bff7f0991d9f02fa bff18ffde069aa60 3fe76b1a2aee2e24 bff457442cf5c8dc 3ff509cdf05058be 3ff5e38dce3b5dc8 bfc09ee669ed56f0 3fb780bc0c6e89a0 bff6f19d436c0d54 3ffda50105ae758c bff80a05348bfd8e bff71c94d7c34040 bfe42bd6a0d2ada0 bff453eaa46c4e02 3fdcc22d7e564780 3fefe23c9fa5b92c bff667007cbb0c5c 3fc702dd30d2d260 bfcf18ccb3c6f740 3fe9c4724683133c 3fa4946ceae362c0 3ff4927ee51deb62 bfd1f8f5d30a1788 bffb52eaf892e148 3ff755e8b18eafe2 3fcbb9ea7b9a9ac0 3fd9df6a3765b910 bfe64ff44514c854 3feb7d2ab748f3ec bfe2c6aede55c220 3ffaca0e4ea70cc6 bff92b489535bbd2 3ff01e11667368be bfd5e6872a9b60b0 3ff1f8dec15d66b8 bff5a0113624e002 bfe0428a62549990 3fc502aaf2cf7180 bfef57b2a18e981c 3fed11f0ed070f94 3ffcf1fc4a19f274 3fd35ea5807e41c8 3fe4d4f4f9bddbb4 3ffe2b4535f363ec bfe0374469ede804 3ff68751628121e8 bfde922e65d907d0 3fee8e4fd8adc064 bfe5b6daa6bd8714 3fe6bc7bdcf64310 3fd669896d4e7f40 3ff558ecccdb1856 bff151d8a1ac6740 bf860a2f46d8ac00 3feab43dc2a3c738 bfd26751418446a0 3fc60385211f14f0 bfe91d58aacf3c98 3febcd2828eb9d8c 3fe68ea893ff7e74 bfee64f6c7f039ac 3ff3be3304258c6c bfcf74d574223b40 bff8400a8a894d86 3ff8a70f8c3f75c8 bffb37fab3091ee6 3fc2f650d0b6c1e0 3fde9f19b511efd0 3ff4c2001da8970e 3ff3306b9e55afa2 3fbd886a12eb7d40 3febc0bfab41e734 3fa9c9d0469d5880 3ff6288e9169effa bf97f06d76741700 bfed46b424f7d180 bff5d11e561b8eb2 bffe237493797944 bff8f012897d6172 bffe1012b41290d6 3fbb35f0d716be40 bf9d9da123d41280 3ffd2c774170c324
arg view str transposed
arg axis int 0
out float64 9,3 : bfde4fc65edd72da bfb20281054a3800 3fa507662581d4b3 3fc168f2f062996a bfa652014ef4183a bfc8fbfe791d64a5 3fc4218ad79df914 3fd4c393f7a44bdf bfe076b8e117a03f bfd1035bf18d2706 3fb769f4c67408d2 3fd1168c7872e1b4 bfb6fc86a84574d2 3fdec2b30332237b 3fc9dc7ae7a9675a 3f5bdb092bad20cd bfbc2c73f6caab3a bfaf4c60c733d880 bfb823ebf4c16f38 bfa42c78e13de896 3fc220ab177a97a1 bfc36823b5bb2d3a 3fd6b3d7a1b6edf6 3fd162f7eea56536 3fa4145f81f03bbd bfce80d2baf408f3 bfb7c554d3c221c3
case float64/3x9x20-transposed-axis2
tol 0
in x float64 3,9,20 : bffd7476d3252ca4 3ff19f30dfba011a bff7b9b98d90d3b6 bffd60042d024786 3fd3011c0e30dd10 3fe0eabbfdf73ea8 bff6c7fea4dfe4fc bfe4090c30d8018c bffc9ee6ceea6c6e bfff1dffe3c0c9d6 bffeffb80766cd8a bffb0df0c45c7f40 3fe17b83e958dee8 3feace43db5701f0 bfecd39f773f1ee4 3ffaf5982187f49c 3fe24d62522c1e18 bff5276b010791d6 bfb075047d2d8280 3ffd18f0e461a024 3fea648ef8f599e4 bff5f21c5a5b33ea 3ffe504e3183ef74 3ff8c0aa8e9f3eea 3fcb04126cd5a040 bff2d6f58374408e bfffefd1f3241e6e 3fd379fe2c7514a0 3fe03fb61d3da9f4 bff6ed4f9fbcdee0 3ff054a91a0e1030 3ffdcb0fcdc545e4 3ff12fa304889ec6 3fea788ec7cf8020 3fe5dc3095b29bc0 3f8807988b023c00 3ff135b5907e377e bffcd683fb4837ca bffb7f83f25f6b4a 3fd803f4daa230b0 3ffb520b02cfffa8 3fdecca7c77a17f8 3ff87e8d09fb327a 3fcb8867d9dcde30 bffa34e5a487ae34 3ff473ffb77fd63e 3ff93015a0f6bef6 bfabe2eafb3809c0 3fc30536d63396c0 bffcce4efc87ade8 bffb59c48d21db28 3ffda4c445db8406 3fe892e7857c2380 bff1bccab7d5eace 3ffd3b823ba050f0 bfba63ee8d2696e0 3ff3a2eda1cb3f86 bfe0fcd8b7638d70 bfeda9101b64e068 bff98049680510c2 3febe3d7c1f60c88 3fc011dc1e5116f0 bff88d404c755428 3ff5837a60e36e12 3fc10c2165b09210 bff8530b28f197cc bffb6a652eb75932 bfeb7c8b476c4308 bff70b379b91622e bfd867beeffe7c18 bfea875c4c3979fc 3ffa52d3b25fe5ae bfee141a1b26850c bfbfd81716418540 3ff442f29fb46b2a 3fb3d0b91ba53ce0 3ffc5d00b4ad50d0 bfd9b8724a41fe30 bff42b096cb786ac bff8c743fedadc20 bfd962ae68c3f2c8 bfedea218ef61d20 3ff1c30927f48128 3ff7deb774463ab8 bfbd6cdca7f91300 3fbd7d4abb045f00 bffcfcc6dfc4f362 bff916a5a3d10e74 bffc1a1eee21b134 bfb09a6cd34c21a0 3fddb2823cc9be10 bfe081b7eb2e2b10 bfea230f77d49c88 bff1bd407f05e22a bfee770366e17648 3ff1631b6a081674 3ffeee9edc9ea99c 3fed3ee25fa002d4 bfd288ef4522fe80 3ff6b614806dcd7c 3ff9255bdbb1843a 3ff9064231d85d72 bfea8cac462e6dd4 3fdecc85cba25e10 3fe4f8069e055148 3fde1514074bf218 3ff0c1ecb6019f4a bff00470d5380a68 bfd3859acf18f800 bff555698e150b74 3feaf2cda3b4eff4 bfeec2709f574c38 3fc8d17f6b2b9670 bfcd298f6d21f650 3fb0cfb226ec4ee0 bffee8c52692bb08 3ff8e84a02a7b48c bff314e6c5d850bc bfb45d8b8149c1c0 bfe1a8064397516c bffe4311c5b2929a 3ffdcc152aa1a1cc 3ff106f9ac3ce8c6 3ff70debda95312a bff1f395cd5ad6ba bffbc1ea3a05e580 bff276630d06dd1c bff140a655a5c608 bff059a833435024 bffa4589f33518fc 3ff90037edea21f4 3ff7b25fcc81b900 bffb8dd4b19affd0 bfdd62b9bf5f5d70 3ff671bc96d4f29c bffe75b02634bc3c 3ffa8ba9c264d88e bfffee7af08925dc 3ff73fd7b137e5fa 3ffe9bc426260188 3fd6b9f8b554b620 3fe8b14c9383213c bff434351a283522 3fdf2c10126779f8 bfffbb377e8ab34c 3fa60901acacdac0 3fe0d6dcbe054740 bfe85f360b9f41a4 bff44652861b0916 bfef71c0ed834ef8 3fee740462151a60 bfff3515d272c2a0 bff77d054b0ed8f2 3fde4090218c8df8 bfd4382a36e015d8 3fe1f1e833f37b48 3ff67aa858656c88 3ff549d341cfd300 bff54e4c6c99f78a 3ff632de97298c5e bfe4a77fd819b57c 3fba519631c31ba0 bfcb971253113030 bffefdb36220a7fc bfff106644ceeb5a 3fc15f864bf0d0f0 3ff8bef05fd54d98 bff138d0d728a0ac 3fd837cf04b9d318 bfffdda6522e34a8 3ffcd3ee79296e46 3fdbe99ac4125698 bffc2bb1947f074c 3ffe22ebd0a2aad2 3ff242ea9d0932fa 3ff5aa47398a241a 3ffa98f8863050ea 3ff97a984a57251e bfe5c64f82bdb1d4 bff00929e1c01b16 3ff11dc6f479b97a bff6f1a676057344 3fa49a76be718540 bfe8530f14fb16c4 3ff6d76f03187baa bfdf026b46fded40 3ff91b934d5075ea bfc6c590112b1ae0 bfd0da425efccdb8 3ff17319ba2fec2c 3ff671f9ef147478 bff2be3da8cf7a6e bfee4a66b9aa8f10 3fe396ed37959c10 bff23dae0df645e4 bfe3c05a9a7a131c 3ff83c5b19eb52ac bffd866d1a4ef548 3fe4fcbcf61eb6bc bfff313d342ec27e bfb43997f99ddca0 3ff8d63ffea9919a bff5498592a15782 3fc89fdb65e629a0 bfb1701e44f6e200 3fe487be5414d134 bff48d5e209af73c 3fd19c4c628ea9f8 bffff06224bcbfae bffd43303b2e91c6 bff74afae313b7ce 3ff0c67b0f4f27f6 bff7a8a70573b7b2 3fee78e241697438 3ff001a945ac8c22 bff340f17c9e6342 3ff24d9442302356 3ff39caa3fa40a86 3ff4776fbd57618a 3fe155e54fdb9074 3fdc1182e1fc1888 3ffd93ef4c988698 3ffd8264811359a2 3fff99aa51deb2aa 3fef7fddc2eaa014 bfcb644d1139e280 bffe040c1920b9ae bfc6673e56528e60 3ff67fe6f59c76f8 3fe6a8c1a71d555c bff629e1d43ac804 3fdeb8b7e92c2630 3ff646d89d7bbd86 bff67a1d61061f64 bfecffe57b86b16c bff4a6603604bbb0 bfdf615146eaa900 3ffba71292134f90 3faa105b34b7a7c0 3ff5fcd650e18a9c bfcb7081c0182e00 3fe0943629e71764 3ff2de937c63d31a 3feb0f4ad2ecfe1c bff16fd54a29723c bff8c173ae55d052 3fff289c8e61f9d6 bff053e0def2a516 3f6795fd3cdc2400 3fc120c4c54073a0 bffe8ceac0cdeb8a 3fec75ad48147138 3ff2a353f9baabf0 bfe8a68cdd41eba4 bfe1d7f4f399a97c 3ff7d47d7206aa18 bffc097e529f7a00 bfcecc547e0f34c0 3ff5f61299b1bfc4 3ff63551c92f6c7e bffdaacd175cac08 3ffb93ff3629e048 3ffc14e21abf4b4a bffbaaeb1f948cce 3ff4e3d3a9e513da 3ff77f3324450394 3ff1974a5c0da410 bfe714de0049c780 3fe0f43927edde30 bfc4f53a8eaf81d0 3ff6ecc06c978cbe 3ff63957b09cda36 3fd6c5f4c3e9f930 bff3b32b922b8698 3ff139af633e7386 bfe9bacbc8255250 3ffd772c663ba766 bfca91f518bbcfe0 3fde87b64e670f00 3ffde76ff7e1cddc 3fffcfec0e27b4dc 3fc5d823c2626020 3fdc81530a63fe10 3fe75bb96abace48 3fcee2abf0b710a0 3feab50a9d28509c 3fe5e85d90ff0770 bffa8ffa66cbd75a 3fac45da2ca9a240 bfda2ce6a4fee118 3fd3486a144cada8 bffd82aec6e40e8c bfe37fd25b17a61c bff612fedb519632 bfe5a695fea207ec bff656b1ea5c2288 bffdfb264d716d62 3ffdcb3d94e3514e bff9bc4a0b4a2b02 3fff16f4aec7b0dc 3ffac1f40651c35e 3fecefac29b16b68 3ff11e5f9157b72c bfd6a09ce3d4c338 bff4759ac8f401ec 3fe2131a29efe3d0 3ff151d63b1f98e6 bff1e48be07d208a bfe9ea1ef798f38c bff24578705f58f0 3ffba5f3304263d4 3ffa7a3056ed2c72 bff038012781ca3a bfeeab2145e2d6ec bffe4b6088be0ab0 bfe695da1c8d1b90 3fd5ca66edf2e758 3fe68a71d895b22c bfd40315e0d5b4e8 bfed8ba820305c80 3feead04d8339494 3ffca335053630c8 3ff3efb4d2f0a1b8 3fd748a34ff54730 3ffe1261b1821204 3fe200643aef3f84 bfffb53b8005cf52 3ffb9adcc9d62442 bffd9c3b2a3d7bb8 bffdd6e04ab44636 bfe701eadafe17a4 3ff37f822a4e21a8 3ffee010c8d59ebc 3ffa5816292e487a bfe836ff2a3fc3d0 bfff21ef527762c8 3fe14071376188d4 3ffdb5e0c315a6c8 3fddaffee475c7b0 3fa0e531ab9b9f40 bfdabff21e016220 bffffbb5ec88e176 3fcd67df5268e9f0 3ff1d3b1394dca4e 3fee540ae8df0034 3fec4adda26a508c bffa80a237414cf8 bff56ebcfa3f985a bfcb7b31d58d3980 bff09f1860e9a434 bff8c12bed63e4c0 3f96af3f917ec780 bfa29671839004c0 3fecf4a511938b3c 3ff252ae5b3dfb80 3fff6293b65e52bc bffe13d2b8509b16 bfe71d39248a5098 3fe1c37f267e765c bffadc6263515d74 bff16f9bcd242490 3ff812e13e0e5632 bfe76981495d0200 bff5f9a64c94c886 3fd1ca243c3835a0 3fa6a6852e85e980 3fe5ea0a55c009ec 3ff6562706f5ade0 3ff01026b624e5da bfb8099a4c1e1ce0 bff5dc25a43b7a56 3fffc4fee2b41492 3fd6f8e2b1774280 bfe48deb8039c3d4 bff37f2cc2b8b168 3ff958e49881f2ea bffa8287468d0d02 3fb5a0efd42d9920 3fe9f9c04be1a340 bfe7c1e202343ecc 3ffcac85f56bc340 3fd87afa18cf4838 bff0e1e4b2f5e61e bff67eff4f3ac376 bff1dcae76015338 3fe5e3c055e2de40 3ff43a65a2685084 bfd051f9ce2057e0 bffcccbdae9f5b48 3fc24518fb8cf2c0 bfe03326cd65b0f4 bffcc8e76defd034 bff7660b5f333124 3fffa860f26191ba bffaff604c80ad1c 3ff7a964836418e4 3ff508489066ecf0 bfe6cce40a0525d4 3fd759b3a54ba210 bff8197d67016718 3fb7fcdf2d7aa080 bfff918cbcb27bea 3fb4df7257d80680 3fe1e6bb3118ceb0 3fecbceedbb4ef44 bffb70d088cdbfba bff6a35f7853290a bfffbd927f834af2 bfdc9e947e1ab840 3ffdd7badf6e4394 bfd2f40a9ffb4578 bff3f67ada6f7dec bffce073d216278a bfdccbe70aa3c210 bfe856c5b21fd264 bffbbf5158e11f72 bff4f39e1f063aec bfe054888483e7e0 3fa21ddc4d046240 3ffd2ef95bc54a08 3fbc7d177735b2e0 3ff80eac5da13fde 3fda992411c23470 3fff70978cb1532e 3fe034c09f503808 bfdabb68640fd7f0 3ff5a98d6bf99958 3ff1eb48f9715f36 bff0297fd8b9ebf4 bfd5f913966a30d8 bfe71837eab4dc1c 3ff9a5195b050c82 3fef0ea7a72f51bc bff23bccfdf79cdc 3fd726491ae50580 bff0e0e25434f9b6 bfed6514b3b09f94 3fd6b9ec763a3358 3fd914cbb6852fb8 3fd271c0dc9b2e90 3ff4190e7ea86e9a 3ffb4abb9ba6b3b4 3ff2b3ba5b9dfe0c bff7c79af75a59a4 bff60db21c794258 bfcb3837452c81b0 3ffc3a98e4164088 bfd7ebe9210d41d8 3ff82b9f62a47b8c bff4c4e20fd3c144 3ff90ff0c0937148 3ff46175073e8b74 3fee142582f14ae8 3fcaf9c902655990 bfc8ff8a2f249f20 bfdcad4c1910e9f8 bfb9ebc99cd04d60 bff7f0991d9f02fa bff18ffde069aa60 3fe76b1a2aee2e24 bff457442cf5c8dc 3ff509cdf05058be 3ff5e38dce3b5dc8 bfc09ee669ed56f0 3fb780bc0c6e89a0 bff6f19d436c0d54 3ffda50105ae758c bff80a05348bfd8e bff71c94d7c34040 bfe42bd6a0d2ada0 bff453eaa46c4e02 3fdcc22d7e564780 3fefe23c9fa5b92c bff667007cbb0c5c 3fc702dd30d2d260 bfcf18ccb3c6f740 3fe9c4724683133c 3fa4946ceae362c0 3ff4927ee51deb62 bfd1f8f5d30a1788 bffb52eaf892e148 3ff755e8b18eafe2 3fcbb9ea7b9a9ac0 3fd9df6a3765b910 bfe64ff44514c854 3feb7d2ab748f3ec bfe2c6aede55c220 3ffaca0e4ea70cc6 bff92b489535bbd2 3ff01e11667368be bfd5e6872a9b60b0 3ff1f8dec15d66b8 bff5a0113624e002 bfe0428a62549990 3fc502aaf2cf7180 bfef57b2a18e981c 3fed11f0ed070f94 3ffcf1fc4a19f274 3fd35ea5807e41c8 3fe4d4f4f9bddbb4 3ffe2b4535f363ec bfe0374469ede804 3ff68751628121e8 bfde922e65d907d0 3fee8e4fd8adc064 bfe5b6daa6bd8714 3fe6bc7bdcf64310 3fd669896d4e7f40 3ff558ecccdb1856 bff151d8a1ac6740 bf860a2f46d8ac00 3feab43dc2a3c738 bfd26751418446a0 3fc60385211f14f0 bfe91d58aacf3c98 3febcd2828eb9d8c 3fe68ea893ff7e74 bfee64f6c7f039ac 3ff3be3304258c6c bfcf74d574223b40 bff8400a8a894d86 3ff8a70f8c3f75c8 bffb37fab3091ee6 3fc2f650d0b6c1e0 3fde9f19b511efd0 3ff4c2001da8970e 3ff3306b9e55afa2 3fbd886a12eb7d40 3febc0bfab41e734 3fa9c9d0469d5880 3ff6288e9169effa bf97f06d76741700 bfed46b424f7d180 bff5d11e561b8eb2 bffe237493797944 bff8f012897d6172 bffe1012b41290d6 3fbb35f0d716be40 bf9d9da123d41280 3ffd2c774170c324
arg view str transposed
arg axis int 2
out float64 20,9 : bfe3d987c7dfba7c 3feb1222a18876f0 3fe7e4267419ca8c 3fd064e6d5e47a43 bfd5388d9931a2d5 3fe86957d3424ad1 bfe48d5b254d2058 3ff110174520c93f bfeb8284a96455dd 3fd9008f8a59300b 3fc807b0715b29fb 3fbe72ed5ec30395 3fe6e7574ee9f449 3fea9bc6b18e58f3 3ff043b188d1ab67 3ff6889bfb030275 3fe5ead0bc0088ed bfbe52eff0f13515 bfe73119a83285b3 bfc4f2f58ade25cb 3ff26fa2e584042c 3f94a259b2965680 3ff583e1df7098d5 3fd4fcbb3cfc332d 3fe9130f08aff787 3fddae6c24621353 bfe1fe960cbec51f bff52bbb56b18925 3fbc7378eb5c0380 3fed540dee6f23db 3ff6293d1d03c01b bfe26289c1c5c7d1 3fd71181ceb5c50d 3fdfd22994a1e8d5 3fbfd8b150afa1cb bfccc8957ca00e85 3fe55c2a0e772ae4 bfd4c43d664811c0 3fb4dd58e42b3280 bfc3352ccf735fe5 bfb003969b13fe4b 3fd515db67d5ef18 bff085b8e848699b 3fd2286d7f12fe8d bfc5fc465d9d28cb 3f9e29f1e406f155 3fa94868bafba1d5 bfcbc39bde8dba20 bff29672fac3ca09 3fdd4001346a4c68 bfa61374cadf0555 bfba897edcdd3360 bf98e998b57a6980 3fe8b795259290f7 3fd1b6226f161d30 bfe581dc4b8f2e19 bfe24f8ea0536d2c 3fe0efd887c2d153 3fd6717b2b29419d 3ff31e5ed6ba882f bfcc150b58306365 bfcfc97ddc157070 3fd73e4d093795ad 3fc9427d210b6f50 3fbbb06babd9de4b bfe79bb66c1a3e08 bfd033d20c49df30 bfec6809f2d0d71c bff634d025854a70 bfc6485fbe9f9a20 3fdc07857f22d9ab bfe88a04cad100cc bfd65c6b96064d58 bff189c196e9c1ff 3fd7a1364125a500 bfea1b484e73400b 3fb83df02d33dd00 bfe212887c1820c9 bff228aac16c81e9 bfe3066b42539da5 3fd5fe91d027ac40 bfd439ffbdc3a9f5 bff0a29ee9289b6f 3fd07d10f3470078 bfc935a017daf76b bfe048cac9e9a265 bfe94f09afd411b1 bfe2f34b536b5b74 bff4f5ddcbb61c51 bfefc9a020974965 bfe44697d309379b bfd4153194f60020 bff2158dadc926d9 bff2743c496c5cdd 3ff27870941f2483 bfa5af0de5471beb 3fef730637ae73bd 3fb2efd76ff45575 3fe17ce0be1fa655 bfd2b43f634a86d0 3fd7b62f3edb7cdd 3fd725f4879ebf88 3ff610ebe5cfb8ef 3fe6e6a08182e017 bfe9223d24a6c1db 3ff6b724f6eec40d 3fa185cd0c8d7180 3fc28e5a992cabc0 bf8c341f4c813e00 bfe3ea0a40143160 3fbe5482f6137e95 3fd980ce54fec30b 3fc47015e6c2394b 3fc8c90d7f214b90 bff5cca25a6b38af 3fadb7a1e43cd6c0 bfeced2a220fa021 3fd13a2e61cc9173 3ff40b087cff594d bfef9bebe7adfc79 bfe5b30de9531cac bfe6b621f5edd3b5 bff00a65c1e5a073 bfe48a582d4d0a67 3fe87071e3ce3464 3fde6580046bd7a8 bff16238d96f823f bf54d3a54e6ecd55 3fab5731888b4b00 3fd6d60de62bca65 bf9825a1d73cf580 bfc26535e76a61f5 bfbbdc4dbda634c0 bfe3d024502a591c 3fc130610ccf3890 3fec498a488893fb 3fb882b67f3e8b35 bff0aea57d3d6c30 3fc5d711d4200b2b bfac3be5589de215 bff30b858d229428 bff3242781c0dcb1 bfc606686014e650 3fe2bddaeef20e43 3fc256b7f68b8c90 3ff2d930cbb1c297 bfc86d6227e46465 bfd3295ff50df6a3 3ff397af8daf1964 3fc4d3a2413f8215 3fef04d2a2ee1174 3fec4178d40ea01d bfe65c9deecc9201 bff071430a068f2f bfdb806500de5593 3fcd510535a98d15 bfb886401969dc4b bfd0d9de1688a4bb 3fce47f091059f15 3fc617460f9f0f25 3fe7de25c09e3df7 3fd4d4790759e0f3 3fddefe876e71bc8 bf99789ba46d6fab bfd1eec86cdb6a85 3fc580a046f40d65 bfd36b102820ddab bfc129b4fb579f4b 3fdec8fa2182b6ed 3fbf3f77038579a0 bfaa53f21c9f4040 bfd2a1a71689ad00 bfc924241672dc85 3fe11d042dc12d41 3fa5c5400fce8015 3ff57105d9ece623 3fd7b0f0204cadb0 3fe180470c9dd617 3fd90f3c9d582d40 bfd24c1c04d64733
case float64/300-reversed
tol 0
in x float64 300 : 3feba9ee56fe8f44 3ff7c6bae9ef8f96 3ff9c0b5d9f0af44 3ffdebc95c5cedda 3fffaafaf25f9fd4 bfd666e2eb5a3b50 3ff7b48c199bbb9e bfe2d97090498a40 bfdb03855c44dfd0 3ffcf5e7821e4802 bff428af9adf4a38 bff282cda02e9ef4 3fa8de18b39ad4c0 bff674f65c065ae0 3ff3de7f413bea38 bffca9f4f5388cd8 bff265d2e6809c04 bfe03d00543a8398 bff3fa363d472ac8 3fb56f1f64438540 bfe71229cfa64244 bfe6888c69548abc 3fe8a0340c719c10 3ffdd83bf4e1f596 bfdb0f9f1f9cde08 3fd431658163c190 bffb9106016b6b9c 3fff03fe4132d048 bffc4d27fc490cc0 bfecd49c936db390 3ff435a1c2de6d3e bfee85ae75aae0f8 3ff7da4ffd21b3c8 bffecce59fde71cc bff7f1f935e9b978 bff9c09b14fd1848 3fedd52df7ca9a48 3ff630d851308dae bffdb363c63f3eac 3fc862fbfe98b2e0 bfdc5d7c4cc2a4b8 3ff7ac2d7839fb08 bffc743b2d3640ba 3fe476a99af3ebc0 3fdf39e14fdd1bc0 3ffbb3b28f2cbc02 bffbec27ff590d62 3ffbfa01e675e2c8 bfef2024f60bafdc bff73106746c9f80 3ffd0d210e73dee0 3ffa6e8afdc95b12 bfe6f751b18df49c bff6a6ca3f03fa6a 3ff37715b596fec0 3fe1d83f1503f3bc bff9abe0a3c37b28 bff6f588d9bfb02c 3fe19ba2d1049594 3ff60f3c37db9866 3faa2e9f291ec000 3ff5a275e79387ce 3fe3c52b9ec09648 3ff043b3c0705ba2 3fed094ca4cb4e3c 3fec260339291b70 bfd34287b1cd3228 3ff2c56a263138b4 bfe63f5544656b9c 3feb8cc8562324dc 3ffca74e3bc5710e bff7187e65539f60 3ff36cf0c1dfba38 3ff30772c7cf163a bff79ebce4b187a6 3fe4210f5849cbd0 3fde6383a9f6b1a0 3ff14f9c3a377a98 bffddca051ff3b9e bff739f204e33e32 bfd86789f2d5b660 3fd0e24fc7588820 3ffc4c81d925823a bfdae3888587b2d8 bfdffae1914b2860 3ff1f76db94b8538 bf813ee52668fd00 bfea585c702a2b64 bffd8eb605f7d652 bfd76ed389f36668 3fc017e2e2d0e420 bfec414e6fd00614 3fe772f868726630 3ff76540f6f6c8b8 3ffe68f46a3c75aa bfe160d716e85f3c bffe296a39b52df2 bff394b9419eb03a 3ff928b185063da6 bfd5c5d38169a618 bf97d25b7b010a80 bff3afebb5fa70d0 3fef3862228342f8 bff07667dfd6fa86 3fe289d948429498 bfecdf98657c40bc 3ff904d5eb2706c6 bfe0bf616436213c bff069e69dc5a3c0 3fe309e76690709c 3ff3dc48e9d1ad80 3fdc36622734be40 bfea4521b1405fbc bff8df0f76120aaa 3ff3236c4dae3956 bfc21b1cce7917f0 bffac3d9d9d226d2 3fee38f0bcaa3a24 bff6861f989bf458 3fc20e836c722330 bff956f8aa83595e bffd74e3904a8d4a 3ff5c1b95e7fa96a 3ffeb837d0928278 3feaf9c0427d3a84 bfd2a485833a5fc8 bff01b9a94405b6c bff1dcd425ce22dc 3ffcbd1d234b9dd4 3fdbbce7d469e090 3ffb632376fbddcc 3fe6aa4c19182f3c 3fec2e94dbd0f398 3fe40593d4474d90 3ffa6ed905200a78 bfd3c9713b32de50 3feeea1bfcc37b34 bf9d6b1701ed5a80 bff6e340c66ff932 bfd887563f480038 3fcc09115ab26ef0 3feb8fa85d997638 3fdd82758c9907c8 bffb0cb30c6ec9ca bff0db766117af78 bff2bf25b87c8da2 bfc01d151f48b700 3feedd52ba3c5be8 3fe5f9ef1651071c 3ff1bfbd96603514 bff47d46b9dc6b58 bfe5d07c1909a73c bff635c3165b7b7c bfd6262841dd3dc0 bfffaf35475394b4 bfed3fd477249224 bfeb6eed17b98ca4 bffb69c6c0615b68 3fe1e97a07bee548 3fe54b3e660aa820 3ffc081f183ce24c bfe81290ac6a7e68 bfe96737395540fc 3ffe290de3c02dbc bff740f04b638ad8 3ffe0ed53291b154 bff842a38ec69fa4 3ffcd599a74d4aea 3ffe01e0201c8574 3f8f49659cf34c00 3ff0b219e4c8dff4 bfe81aa53f9dc0d8 bfff6e555c6a9a9a 3fd1add45fbfa6c8 3fea160bc41b54d0 3ff9a42305d5dfea 3fd9b79c690e2020 3fe9b7e7f555cec8 bffb3ae7675cdda2 bff09b2109576336 bf71751f86a34e00 bffffdef6f58237e bfec8f33afa60284 bfa27c7274e80300 bfe2953a3a4b1a7c bff9fa97a0d59c40 3feab4a1949c3ac4 bfeccc7edd3f42c8 bfd1d4bfe1a37bd8 3fe8dc3084e2597c 3fc9a5735e63d5c0 3ffc2c7d51775a90 bffc112728b58868 bfe27b03516944f8 bfef31e107830d48 3ff78d7f4889b77a bfe30e992377ab10 3ff15abc46ef6d94 3ff16666d9638bd6 3fe4c16b42830cc0 3fd7ff408ed3c200 3ffb449337096510 bff5e374655e2ace 3fe330ddc449e100 bfea2214b3d864c8 3fb9267aab98dde0 3ff635c85d9be304 3fed1e8a122569c8 bff83a87500c3d10 3ff6cf8e1cfbd066 bfac14c3a7da5140 bfed5edcccb79014 bff06d563043c760 bfe97f9d68789ae4 bfff78a181dff754 bffc8723e0f450f6 bfd0b9a54b7e7120 bffdc220602fc55e 3fbd5b35bffdda40 3fd45b7289fd97e0 bfd758d0dca0b898 3fb72fc813c94fe0 3ffe5d846db8f060 bfe7958cee021478 bfe4aa7058c613b0 3ffbf9572d8bac66 bff818f414c2914a bfe4941e2eb4c04c 3fee16a508d1517c bffaad34111b2a60 3ff09a1404e4df3e 3ffa2c7356b65b44 3ffd55d4e1bad884 bff8c0fdacf9d38a 3ff815dad9f6b77e 3fe98d96cb55fd40 bfdcb02b21cf80c8 3fce81fc300b30a0 bff5aa7b2460bdac bffb259b9bddd6a8 bfedccfa036afbc8 bfa97f992646a800 bffc8aa3b4a9ef26 3fe8ecd7137f4770 3fec6ecfe66db0d4 bfe28e8c0f6eb3d0 3febf0645f4bd9dc bfa4996a2cf566c0 bfeca58f8b760b50 3fcc2f7c7a2f3b70 3ffbb91f5ebc0256 3ff252d24735d078 3ffe08fa283629ae bfffad58aa36886e bff3bb3bb9cb0c92 3fe03c0474d41040 3ffb1130ae270780 bff8ef3fdf0e74aa bff828a5fef9da3c 3ffcd9bee4a266ba 3ffe8db71004249c bff6cc447cd5bc16 3fea13146a9eb43c 3ffb1c28c88afb6c 3ff6e16aad728fc0 3ff94b8e4454e60e bff8289a9522ee9e 3ffebe67a946850c 3ff9f413f79c60bc bfc793756898e4f0 3fe79c889fa658f8 3ff6f727152056fa 3fde27c9a33489d8 bfda83b862be6a78 3fe366039220a3a0 3ff2ccfad3baca7e 3ffe7d2877404376 3fefbe4960fb68c0 3fe00b17359b0a74 bfff3878aba0a4a8 3ffb661323d4fa74 bff8d3a09e97cd54 3fe5bd862077ded4 3ffe594ac5b15022 3ff5f8f018c8fba8 bfe48da47dc806b4 3ff190c2996571b4 bffdc07b6e857980 bfbf967881050000 3fe4a26027dd41d8 3fe9c133df0b0e44 bfeeccdbe0407bf8 bffe3b1adf6d6332 bfe013f209bdcd5c bffd21d80391b914 bffb26fe254708a4 bff1d8cb1d245ba6 bfde74995a763b30 3ff7c9fac1fdf620 3ff0461a171799bc
arg view str reversed
arg axis none
out float64 - : 3fa1f5d39bedf0cb
case float64/300-every-second
tol 0
in x float64 300 : 3feba9ee56fe8f44 3ff7c6bae9ef8f96 3ff9c0b5d9f0af44 3ffdebc95c5cedda 3fffaafaf25f9fd4 bfd666e2eb5a3b50 3ff7b48c199bbb9e bfe2d97090498a40 bfdb03855c44dfd0 3ffcf5e7821e4802 bff428af9adf4a38 bff282cda02e9ef4 3fa8de18b39ad4c0 bff674f65c065ae0 3ff3de7f413bea38 bffca9f4f5388cd8 bff265d2e6809c04 bfe03d00543a8398 bff3fa363d472ac8 3fb56f1f64438540 bfe71229cfa64244 bfe6888c69548abc 3fe8a0340c719c10 3ffdd83bf4e1f596 bfdb0f9f1f9cde08 3fd431658163c190 bffb9106016b6b9c 3fff03fe4132d048 bffc4d27fc490cc0 bfecd49c936db390 3ff435a1c2de6d3e bfee85ae75aae0f8 3ff7da4ffd21b3c8 bffecce59fde71cc bff7f1f935e9b978 bff9c09b14fd1848 3fedd52df7ca9a48 3ff630d851308dae bffdb363c63f3eac 3fc862fbfe98b2e0 bfdc5d7c4cc2a4b8 3ff7ac2d7839fb08 bffc743b2d3640ba 3fe476a99af3ebc0 3fdf39e14fdd1bc0 3ffbb3b28f2cbc02 bffbec27ff590d62 3ffbfa01e675e2c8 bfef2024f60bafdc bff73106746c9f80 3ffd0d210e73dee0 3ffa6e8afdc95b12 bfe6f751b18df49c bff6a6ca3f03fa6a 3ff37715b596fec0 3fe1d83f1503f3bc bff9abe0a3c37b28 bff6f588d9bfb02c 3fe19ba2d1049594 3ff60f3c37db9866 3faa2e9f291ec000 3ff5a275e79387ce 3fe3c52b9ec09648 3ff043b3c0705ba2 3fed094ca4cb4e3c 3fec260339291b70 bfd34287b1cd3228 3ff2c56a263138b4 bfe63f5544656b9c 3feb8cc8562324dc 3ffca74e3bc5710e bff7187e65539f60 3ff36cf0c1dfba38 3ff30772c7cf163a bff79ebce4b187a6 3fe4210f5849cbd0 3fde6383a9f6b1a0 3ff14f9c3a377a98 bffddca051ff3b9e bff739f204e33e32 bfd86789f2d5b660 3fd0e24fc7588820 3ffc4c81d925823a bfdae3888587b2d8 bfdffae1914b2860 3ff1f76db94b8538 bf813ee52668fd00 bfea585c702a2b64 bffd8eb605f7d652 bfd76ed389f36668 3fc017e2e2d0e420 bfec414e6fd00614 3fe772f868726630 3ff76540f6f6c8b8 3ffe68f46a3c75aa bfe160d716e85f3c bffe296a39b52df2 bff394b9419eb03a 3ff928b185063da6 bfd5c5d38169a618 bf97d25b7b010a80 bff3afebb5fa70d0 3fef3862228342f8 bff07667dfd6fa86 3fe289d948429498 bfecdf98657c40bc 3ff904d5eb2706c6 bfe0bf616436213c bff069e69dc5a3c0 3fe309e76690709c 3ff3dc48e9d1ad80 3fdc36622734be40 bfea4521b1405fbc bff8df0f76120aaa 3ff3236c4dae3956 bfc21b1cce7917f0 bffac3d9d9d226d2 3fee38f0bcaa3a24 bff6861f989bf458 3fc20e836c722330 bff956f8aa83595e bffd74e3904a8d4a 3ff5c1b95e7fa96a 3ffeb837d0928278 3feaf9c0427d3a84 bfd2a485833a5fc8 bff01b9a94405b6c bff1dcd425ce22dc 3ffcbd1d234b9dd4 3fdbbce7d469e090 3ffb632376fbddcc 3fe6aa4c19182f3c 3fec2e94dbd0f398 3fe40593d4474d90 3ffa6ed905200a78 bfd3c9713b32de50 3feeea1bfcc37b34 bf9d6b1701ed5a80 bff6e340c66ff932 bfd887563f480038 3fcc09115ab26ef0 3feb8fa85d997638 3fdd82758c9907c8 bffb0cb30c6ec9ca bff0db766117af78 bff2bf25b87c8da2 bfc01d151f48b700 3feedd52ba3c5be8 3fe5f9ef1651071c 3ff1bfbd96603514 bff47d46b9dc6b58 bfe5d07c1909a73c bff635c3165b7b7c bfd6262841dd3dc0 bfffaf35475394b4 bfed3fd477249224 bfeb6eed17b98ca4 bffb69c6c0615b68 3fe1e97a07bee548 3fe54b3e660aa820 3ffc081f183ce24c bfe81290ac6a7e68 bfe96737395540fc 3ffe290de3c02dbc bff740f04b638ad8 3ffe0ed53291b154 bff842a38ec69fa4 3ffcd599a74d4aea 3ffe01e0201c8574 3f8f49659cf34c00 3ff0b219e4c8dff4 bfe81aa53f9dc0d8 bfff6e555c6a9a9a 3fd1add45fbfa6c8 3fea160bc41b54d0 3ff9a42305d5dfea 3fd9b79c690e2020 3fe9b7e7f555cec8 bffb3ae7675cdda2 bff09b2109576336 bf71751f86a34e00 bffffdef6f58237e bfec8f33afa60284 bfa27c7274e80300 bfe2953a3a4b1a7c bff9fa97a0d59c40 3feab4a1949c3ac4 bfeccc7edd3f42c8 bfd1d4bfe1a37bd8 3fe8dc3084e2597c 3fc9a5735e63d5c0 3ffc2c7d51775a90 bffc112728b58868 bfe27b03516944f8 bfef31e107830d48 3ff78d7f4889b77a bfe30e992377ab10 3ff15abc46ef6d94 3ff16666d9638bd6 3fe4c16b42830cc0 3fd7ff408ed3c200 3ffb449337096510 bff5e374655e2ace 3fe330ddc449e100 bfea2214b3d864c8 3fb9267aab98dde0 3ff635c85d9be304 3fed1e8a122569c8 bff83a87500c3d10 3ff6cf8e1cfbd066 bfac14c3a7da5140 bfed5edcccb79014 bff06d563043c760 bfe97f9d68789ae4 bfff78a181dff754 bffc8723e0f450f6 bfd0b9a54b7e7120 bffdc220602fc55e 3fbd5b35bffdda40 3fd45b7289fd97e0 bfd758d0dca0b898 3fb72fc813c94fe0 3ffe5d846db8f060 bfe7958cee021478 bfe4aa7058c613b0 3ffbf9572d8bac66 bff818f414c2914a bfe4941e2eb4c04c 3fee16a508d1517c bffaad34111b2a60 3ff09a1404e4df3e 3ffa2c7356b65b44 3ffd55d4e1bad884 bff8c0fdacf9d38a 3ff815dad9f6b77e 3fe98d96cb55fd40 bfdcb02b21cf80c8 3fce81fc300b30a0 bff5aa7b2460bdac bffb259b9bddd6a8 bfedccfa036afbc8 bfa97f992646a800 bffc8aa3b4a9ef26 3fe8ecd7137f4770 3fec6ecfe66db0d4 bfe28e8c0f6eb3d0 3febf0645f4bd9dc bfa4996a2cf566c0 bfeca58f8b760b50 3fcc2f7c7a2f3b70 3ffbb91f5ebc0256 3ff252d24735d078 3ffe08fa283629ae bfffad58aa36886e bff3bb3bb9cb0c92 3fe03c0474d41040 3ffb1130ae270780 bff8ef3fdf0e74aa bff828a5fef9da3c 3ffcd9bee4a266ba 3ffe8db71004249c bff6cc447cd5bc16 3fea13146a9eb43c 3ffb1c28c88afb6c 3ff6e16aad728fc0 3ff94b8e4454e60e bff8289a9522ee9e 3ffebe67a946850c 3ff9f413f79c60bc bfc793756898e4f0 3fe79c889fa658f8 3ff6f727152056fa 3fde27c9a33489d8 bfda83b862be6a78 3fe366039220a3a0 3ff2ccfad3baca7e 3ffe7d2877404376 3fefbe4960fb68c0 3fe00b17359b0a74 bfff3878aba0a4a8 3ffb661323d4fa74 bff8d3a09e97cd54 3fe5bd862077ded4 3ffe594ac5b15022 3ff5f8f018c8fba8 bfe48da47dc806b4 3ff190c2996571b4 bffdc07b6e857980 bfbf967881050000 3fe4a26027dd41d8 3fe9c133df0b0e44 bfeeccdbe0407bf8 bffe3b1adf6d6332 bfe013f209bdcd5c bffd21d80391b914 bffb26fe254708a4 bff1d8cb1d245ba6 bfde74995a763b30 3ff7c9fac1fdf620 3ff0461a171799bc
arg view str every-second
arg axis none
out float64 - : 3f9d7da3f470aee8
case int8/n0
tol 0
in x int8 0 :
out float64 - : fff8000000000000
case int8/n1
tol 0
in x int8 1 : 127
out float64 - : 405fc00000000000
case int8/n2
tol 0
in x int8 2 : 127 -128
out float64 - : bfe0000000000000
case int8/n9
tol 0
in x int8 9 : 127 -128 -90 95 18 11 82 72 92
out float64 - : 403f000000000000
case int8/special
tol 0
in x int8 12 : 3 0 127 1 3 -128 0 2 127 1 2 3
out float64 - : 4027800000000000
case int8/3x4-all
tol 0
in x int8 3,4 : 127 -128 -71 82 -74 -53 45 -61 -28 76 -64 -7
arg axis none
out float64 - : c02a000000000000
case int8/3x4-axis0
tol 0
in x int8 3,4 : 127 -128 -71 82 -74 -53 45 -61 -28 76 -64 -7
arg axis int 0
out float64 4 : 4020aaaaaaaaaaab c041800000000000 c03e000000000000 4012aaaaaaaaaaab
case int8/3x4-axis1
tol 0
in x int8 3,4 : 127 -128 -71 82 -74 -53 45 -61 -28 76 -64 -7
arg axis int 1
out float64 3 : 4004000000000000 c041e00000000000 c017000000000000
case int8/3x4-axis-1
tol 0
in x int8 3,4 : 127 -128 -71 82 -74 -53 45 -61 -28 76 -64 -7
arg axis int -1
out float64 3 : 4004000000000000 c041e00000000000 c017000000000000
case int8/3x4-axis-2
tol 0
in x int8 3,4 : 127 -128 -71 82 -74 -53 45 -61 -28 76 -64 -7
arg axis int -2
out float64 4 : 4020aaaaaaaaaaab c041800000000000 c03e000000000000 4012aaaaaaaaaaab
case int8/3x4-axes0+1
tol 0
in x int8 3,4 : 127 -128 -71 82 -74 -53 45 -61 -28 76 -64 -7
arg axis ints 0,1
out float64 - : c02a000000000000
case int8/3x4-axes1+0
tol 0
in x int8 3,4 : 127 -128 -71 82 -74 -53 45 -61 -28 76 -64 -7
arg axis ints 1,0
out float64 - : c02a000000000000
case int8/2x3x4-all
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis none
out float64 - : 4017000000000000
case int8/2x3x4-axis0
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis int 0
out float64 3,4 : 4055c00000000000 c058800000000000 4040400000000000 c03b000000000000 c042400000000000 4035000000000000 c04d000000000000 404f000000000000 4048c00000000000 403c800000000000 4043400000000000 c03e800000000000
case int8/2x3x4-axis1
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis int 1
out float64 2,4 : 4050aaaaaaaaaaab c037555555555555 4000000000000000 c01eaaaaaaaaaaab 0000000000000000 c022000000000000 401aaaaaaaaaaaab 4025555555555555
case int8/2x3x4-axis2
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis int 2
out float64 2,3 : c028800000000000 4026000000000000 403d800000000000 4023000000000000 c030c00000000000 402b000000000000
case int8/2x3x4-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis ints 0,2
out float64 3 : bff6000000000000 c007000000000000 4035800000000000
case int8/2x3x4-axes1+2
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis ints 1,2
out float64 2 : 4022d55555555555 4000aaaaaaaaaaab
case int8/2x3x4-axes0+1
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis ints 0,1
out float64 4 : 4040aaaaaaaaaaab c0302aaaaaaaaaab 4011555555555555 3ff8000000000000
case int8/2x3x4-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis ints 0,1,2
out float64 - : 4017000000000000
case int8/2x3x4-axes
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis ints -
out float64 2,3,4 : 405fc00000000000 c060000000000000 c008000000000000 c046800000000000 4031000000000000 404c000000000000 c054c00000000000 404b000000000000 404c000000000000 4000000000000000 4057000000000000 c040000000000000 4047800000000000 c051000000000000 4051000000000000 c022000000000000 c056800000000000 c02c000000000000 c040800000000000 4051800000000000 4045800000000000 404b800000000000 c02e000000000000 c03d000000000000
case int8/2x3x4-axis1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 4050aaaaaaaaaaab c037555555555555 4000000000000000 c01eaaaaaaaaaaab 0000000000000000 c022000000000000 401aaaaaaaaaaaab 4025555555555555
case int8/2x3x4-all-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg keepdims bool 1
out float64 1,1,1 : 4017000000000000
case int8/2x3x4-axes-keepdims
tol 0
in x int8 2,3,4 : 127 -128 -3 -45 17 56 -83 54 56 2 92 -32 47 -68 68 -9 -90 -14 -33 70 43 55 -15 -29
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : bff6000000000000 c007000000000000 4035800000000000
case int8/3x1-all
tol 0
in x int8 3,1 : 127 -128 -47
arg axis none
out float64 - : c030000000000000
case int8/3x1-axis0
tol 0
in x int8 3,1 : 127 -128 -47
arg axis int 0
out float64 1 : c030000000000000
case int8/3x1-axis1
tol 0
in x int8 3,1 : 127 -128 -47
arg axis int 1
out float64 3 : 405fc00000000000 c060000000000000 c047800000000000
case int8/2x0x3-all
tol 0
in x int8 2,0,3 :
arg axis none
out float64 - : fff8000000000000
case int8/2x0x3-axis0
tol 0
in x int8 2,0,3 :
arg axis int 0
out float64 0,3 :
case int8/2x0x3-axis1
tol 0
in x int8 2,0,3 :
arg axis int 1
out float64 2,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case int8/2x0x3-axis2
tol 0
in x int8 2,0,3 :
arg axis int 2
out float64 2,0 :
case int8/2x0x3-axis1-keepdims
tol 0
in x int8 2,0,3 :
arg axis int 1
arg keepdims bool 1
out float64 2,1,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case int8/2x0x3-all-keepdims
tol 0
in x int8 2,0,3 :
arg keepdims bool 1
out float64 1,1,1 : fff8000000000000
case int8/2x0x3-axes-keepdims
tol 0
in x int8 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out float64 1,0,1 :
case int8/scalar-all
tol 0
in x int8 - : 127
arg axis none
out float64 - : 405fc00000000000
case int64/n0
tol 0
in x int64 0 :
out float64 - : fff8000000000000
case int64/n1
tol 0
in x int64 1 : 9223372036854775807
out float64 - : 43e0000000000000
case int64/n2
tol 0
in x int64 2 : 9223372036854775807 -9223372036854775808
out float64 - : 0000000000000000
case int64/n9
tol 0
in x int64 9 : 9223372036854775807 -9223372036854775808 88 -33 -27 -68 -88 -16 19
out float64 - : c02bc71c71c71c72
case int64/special
tol 0
in x int64 12 : 3 0 9223372036854775807 1 3 -9223372036854775808 0 2 9223372036854775807 1 2 3
out float64 - : 43a5555555555555
case int64/3x4-all
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -43 -53 76 -26 -18 -9 -18 -8 88 97
arg axis none
out float64 - : 401caaaaaaaaaaab
case int64/3x4-axis0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -43 -53 76 -26 -18 -9 -18 -8 88 97
arg axis int 0
out float64 4 : 43c5555555555555 c3c5555555555555 4022000000000000 4027555555555555
case int64/3x4-axis1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -43 -53 76 -26 -18 -9 -18 -8 88 97
arg axis int 1
out float64 3 : c038000000000000 4017000000000000 4043e00000000000
case int64/3x4-axis-1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -43 -53 76 -26 -18 -9 -18 -8 88 97
arg axis int -1
out float64 3 : c038000000000000 4017000000000000 4043e00000000000
case int64/3x4-axis-2
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -43 -53 76 -26 -18 -9 -18 -8 88 97
arg axis int -2
out float64 4 : 43c5555555555555 c3c5555555555555 4022000000000000 4027555555555555
case int64/3x4-axes0+1
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -43 -53 76 -26 -18 -9 -18 -8 88 97
arg axis ints 0,1
out float64 - : 401caaaaaaaaaaab
case int64/3x4-axes1+0
tol 0
in x int64 3,4 : 9223372036854775807 -9223372036854775808 -43 -53 76 -26 -18 -9 -18 -8 88 97
arg axis ints 1,0
out float64 - : 401caaaaaaaaaaab
case int64/2x3x4-all
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis none
out float64 - : bfa5555555555555
case int64/2x3x4-axis0
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis int 0
out float64 3,4 : 43d0000000000000 c3d0000000000000 c050a00000000000 bff8000000000000 c040800000000000 c03a000000000000 4041400000000000 4012000000000000 c023000000000000 c024000000000000 c01a000000000000 c022000000000000
case int64/2x3x4-axis1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis int 1
out float64 2,4 : 43c5555555555555 c3c5555555555555 c01eaaaaaaaaaaab c022aaaaaaaaaaab c02aaaaaaaaaaaab 4032aaaaaaaaaaab c032000000000000 4015555555555555
case int64/2x3x4-axis2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis int 2
out float64 2,3 : c03e800000000000 c036800000000000 c00a000000000000 c00e000000000000 4029000000000000 c02c800000000000
case int64/2x3x4-axes0+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis ints 0,2
out float64 3 : c031200000000000 c014000000000000 c021800000000000
case int64/2x3x4-axes1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis ints 1,2
out float64 2 : c032c00000000000 bffd555555555555
case int64/2x3x4-axes0+1
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis ints 0,1
out float64 4 : 43b5555555555555 c3b5555555555555 c029aaaaaaaaaaab c000000000000000
case int64/2x3x4-axes0+1+2
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis ints 0,1,2
out float64 - : bfa5555555555555
case int64/2x3x4-axes
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis ints -
out float64 2,3,4 : 43e0000000000000 c3e0000000000000 c054400000000000 c044800000000000 c037000000000000 0000000000000000 c03c000000000000 c043800000000000 c04b000000000000 c058400000000000 4055800000000000 404a000000000000 c040000000000000 403f000000000000 c04a000000000000 4043000000000000 c045800000000000 c04a000000000000 4058400000000000 4048000000000000 4041800000000000 4053400000000000 c058c00000000000 c051800000000000
case int64/2x3x4-axis1-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 43c5555555555555 c3c5555555555555 c01eaaaaaaaaaaab c022aaaaaaaaaaab c02aaaaaaaaaaaab 4032aaaaaaaaaaab c032000000000000 4015555555555555
case int64/2x3x4-all-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg keepdims bool 1
out float64 1,1,1 : bfa5555555555555
case int64/2x3x4-axes-keepdims
tol 0
in x int64 2,3,4 : 9223372036854775807 -9223372036854775808 -81 -41 -23 0 -28 -39 -54 -97 86 52 -32 31 -52 38 -43 -52 97 48 35 77 -99 -70
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : c031200000000000 c014000000000000 c021800000000000
case int64/3x1-all
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 51
arg axis none
out float64 - : 4031000000000000
case int64/3x1-axis0
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 51
arg axis int 0
out float64 1 : 4031000000000000
case int64/3x1-axis1
tol 0
in x int64 3,1 : 9223372036854775807 -9223372036854775808 51
arg axis int 1
out float64 3 : 43e0000000000000 c3e0000000000000 4049800000000000
case int64/2x0x3-all
tol 0
in x int64 2,0,3 :
arg axis none
out float64 - : fff8000000000000
case int64/2x0x3-axis0
tol 0
in x int64 2,0,3 :
arg axis int 0
out float64 0,3 :
case int64/2x0x3-axis1
tol 0
in x int64 2,0,3 :
arg axis int 1
out float64 2,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case int64/2x0x3-axis2
tol 0
in x int64 2,0,3 :
arg axis int 2
out float64 2,0 :
case int64/2x0x3-axis1-keepdims
tol 0
in x int64 2,0,3 :
arg axis int 1
arg keepdims bool 1
out float64 2,1,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case int64/2x0x3-all-keepdims
tol 0
in x int64 2,0,3 :
arg keepdims bool 1
out float64 1,1,1 : fff8000000000000
case int64/2x0x3-axes-keepdims
tol 0
in x int64 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out float64 1,0,1 :
case int64/scalar-all
tol 0
in x int64 - : 9223372036854775807
arg axis none
out float64 - : 43e0000000000000
case uint8/n0
tol 0
in x uint8 0 :
out float64 - : fff8000000000000
case uint8/n1
tol 0
in x uint8 1 : 255
out float64 - : 406fe00000000000
case uint8/n2
tol 0
in x uint8 2 : 255 0
out float64 - : 405fe00000000000
case uint8/n9
tol 0
in x uint8 9 : 255 0 18 62 8 100 34 68 36
out float64 - : 4050238e38e38e39
case uint8/special
tol 0
in x uint8 12 : 3 0 255 1 3 0 0 2 255 1 2 3
out float64 - : 4045e00000000000
case uint8/3x4-all
tol 0
in x uint8 3,4 : 255 0 66 28 96 75 35 53 50 12 19 33
arg axis none
out float64 - : 404e155555555555
case uint8/3x4-axis0
tol 0
in x uint8 3,4 : 255 0 66 28 96 75 35 53 50 12 19 33
arg axis int 0
out float64 4 : 4060b55555555555 403d000000000000 4044000000000000 4043000000000000
case uint8/3x4-axis1
tol 0
in x uint8 3,4 : 255 0 66 28 96 75 35 53 50 12 19 33
arg axis int 1
out float64 3 : 4055d00000000000 4050300000000000 403c800000000000
case uint8/3x4-axis-1
tol 0
in x uint8 3,4 : 255 0 66 28 96 75 35 53 50 12 19 33
arg axis int -1
out float64 3 : 4055d00000000000 4050300000000000 403c800000000000
case uint8/3x4-axis-2
tol 0
in x uint8 3,4 : 255 0 66 28 96 75 35 53 50 12 19 33
arg axis int -2
out float64 4 : 4060b55555555555 403d000000000000 4044000000000000 4043000000000000
case uint8/3x4-axes0+1
tol 0
in x uint8 3,4 : 255 0 66 28 96 75 35 53 50 12 19 33
arg axis ints 0,1
out float64 - : 404e155555555555
case uint8/3x4-axes1+0
tol 0
in x uint8 3,4 : 255 0 66 28 96 75 35 53 50 12 19 33
arg axis ints 1,0
out float64 - : 404e155555555555
case uint8/2x3x4-all
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis none
out float64 - : 404b4aaaaaaaaaab
case uint8/2x3x4-axis0
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis int 0
out float64 3,4 : 4060a00000000000 4042000000000000 404dc00000000000 4047400000000000 4037000000000000 4046000000000000 4054c00000000000 402a000000000000 4053800000000000 4051000000000000 4040c00000000000 4042c00000000000
case uint8/2x3x4-axis1
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis int 1
out float64 2,4 : 405c155555555555 403e555555555555 404b555555555555 403eaaaaaaaaaaab 4045d55555555555 4051155555555555 404f555555555555 4041000000000000
case uint8/2x3x4-axis2
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis int 2
out float64 2,3 : 4051f00000000000 4042600000000000 404f400000000000 4050700000000000 4046600000000000 4047000000000000
case uint8/2x3x4-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis ints 0,2
out float64 3 : 4051300000000000 4044600000000000 404b200000000000
case uint8/2x3x4-axes1+2
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis ints 1,2
out float64 2 : 404c800000000000 404a155555555555
case uint8/2x3x4-axes0+1
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis ints 0,1
out float64 4 : 4053800000000000 4048aaaaaaaaaaab 404d555555555555 40402aaaaaaaaaab
case uint8/2x3x4-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis ints 0,1,2
out float64 - : 404b4aaaaaaaaaab
case uint8/2x3x4-axes
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis ints -
out float64 2,3,4 : 406fe00000000000 0000000000000000 4038000000000000 4020000000000000 3ff0000000000000 404a800000000000 4052400000000000 4034000000000000 4054400000000000 4043000000000000 4050c00000000000 4050000000000000 4026000000000000 4052000000000000 4057c00000000000 4055400000000000 4046800000000000 4041800000000000 4057400000000000 4018000000000000 4052c00000000000 4058800000000000 0000000000000000 4026000000000000
case uint8/2x3x4-axis1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 405c155555555555 403e555555555555 404b555555555555 403eaaaaaaaaaaab 4045d55555555555 4051155555555555 404f555555555555 4041000000000000
case uint8/2x3x4-all-keepdims
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg keepdims bool 1
out float64 1,1,1 : 404b4aaaaaaaaaab
case uint8/2x3x4-axes-keepdims
tol 0
in x uint8 2,3,4 : 255 0 24 8 1 53 73 20 81 38 67 64 11 72 95 85 45 35 93 6 75 98 0 11
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : 4051300000000000 4044600000000000 404b200000000000
case uint8/3x1-all
tol 0
in x uint8 3,1 : 255 0 35
arg axis none
out float64 - : 40582aaaaaaaaaab
case uint8/3x1-axis0
tol 0
in x uint8 3,1 : 255 0 35
arg axis int 0
out float64 1 : 40582aaaaaaaaaab
case uint8/3x1-axis1
tol 0
in x uint8 3,1 : 255 0 35
arg axis int 1
out float64 3 : 406fe00000000000 0000000000000000 4041800000000000
case uint8/2x0x3-all
tol 0
in x uint8 2,0,3 :
arg axis none
out float64 - : fff8000000000000
case uint8/2x0x3-axis0
tol 0
in x uint8 2,0,3 :
arg axis int 0
out float64 0,3 :
case uint8/2x0x3-axis1
tol 0
in x uint8 2,0,3 :
arg axis int 1
out float64 2,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case uint8/2x0x3-axis2
tol 0
in x uint8 2,0,3 :
arg axis int 2
out float64 2,0 :
case uint8/2x0x3-axis1-keepdims
tol 0
in x uint8 2,0,3 :
arg axis int 1
arg keepdims bool 1
out float64 2,1,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case uint8/2x0x3-all-keepdims
tol 0
in x uint8 2,0,3 :
arg keepdims bool 1
out float64 1,1,1 : fff8000000000000
case uint8/2x0x3-axes-keepdims
tol 0
in x uint8 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out float64 1,0,1 :
case uint8/scalar-all
tol 0
in x uint8 - : 255
arg axis none
out float64 - : 406fe00000000000
case bool/n0
tol 0
in x bool 0 :
out float64 - : fff8000000000000
case bool/n1
tol 0
in x bool 1 : 1
out float64 - : 3ff0000000000000
case bool/n2
tol 0
in x bool 2 : 0 1
out float64 - : 3fe0000000000000
case bool/n9
tol 0
in x bool 9 : 1 1 0 1 1 0 1 0 1
out float64 - : 3fe5555555555555
case bool/special
tol 0
in x bool 6 : 1 0 0 1 1 0
out float64 - : 3fe0000000000000
case bool/3x4-all
tol 0
in x bool 3,4 : 1 0 0 1 1 0 1 0 1 0 0 1
arg axis none
out float64 - : 3fe0000000000000
case bool/3x4-axis0
tol 0
in x bool 3,4 : 1 0 0 1 1 0 1 0 1 0 0 1
arg axis int 0
out float64 4 : 3ff0000000000000 0000000000000000 3fd5555555555555 3fe5555555555555
case bool/3x4-axis1
tol 0
in x bool 3,4 : 1 0 0 1 1 0 1 0 1 0 0 1
arg axis int 1
out float64 3 : 3fe0000000000000 3fe0000000000000 3fe0000000000000
case bool/3x4-axis-1
tol 0
in x bool 3,4 : 1 0 0 1 1 0 1 0 1 0 0 1
arg axis int -1
out float64 3 : 3fe0000000000000 3fe0000000000000 3fe0000000000000
case bool/3x4-axis-2
tol 0
in x bool 3,4 : 1 0 0 1 1 0 1 0 1 0 0 1
arg axis int -2
out float64 4 : 3ff0000000000000 0000000000000000 3fd5555555555555 3fe5555555555555
case bool/3x4-axes0+1
tol 0
in x bool 3,4 : 1 0 0 1 1 0 1 0 1 0 0 1
arg axis ints 0,1
out float64 - : 3fe0000000000000
case bool/3x4-axes1+0
tol 0
in x bool 3,4 : 1 0 0 1 1 0 1 0 1 0 0 1
arg axis ints 1,0
out float64 - : 3fe0000000000000
case bool/2x3x4-all
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis none
out float64 - : 3fdd555555555555
case bool/2x3x4-axis0
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis int 0
out float64 3,4 : 3fe0000000000000 3fe0000000000000 3ff0000000000000 3fe0000000000000 3fe0000000000000 3fe0000000000000 0000000000000000 0000000000000000 0000000000000000 3fe0000000000000 3fe0000000000000 3ff0000000000000
case bool/2x3x4-axis1
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis int 1
out float64 2,4 : 0000000000000000 3fe5555555555555 3fe5555555555555 3fe5555555555555 3fe5555555555555 3fd5555555555555 3fd5555555555555 3fd5555555555555
case bool/2x3x4-axis2
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis int 2
out float64 2,3 : 3fe0000000000000 3fd0000000000000 3fe8000000000000 3fe8000000000000 3fd0000000000000 3fd0000000000000
case bool/2x3x4-axes0+2
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis ints 0,2
out float64 3 : 3fe4000000000000 3fd0000000000000 3fe0000000000000
case bool/2x3x4-axes1+2
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis ints 1,2
out float64 2 : 3fe0000000000000 3fdaaaaaaaaaaaab
case bool/2x3x4-axes0+1
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis ints 0,1
out float64 4 : 3fd5555555555555 3fe0000000000000 3fe0000000000000 3fe0000000000000
case bool/2x3x4-axes0+1+2
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis ints 0,1,2
out float64 - : 3fdd555555555555
case bool/2x3x4-axes
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis ints -
out float64 2,3,4 : 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 3ff0000000000000
case bool/2x3x4-axis1-keepdims
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 0000000000000000 3fe5555555555555 3fe5555555555555 3fe5555555555555 3fe5555555555555 3fd5555555555555 3fd5555555555555 3fd5555555555555
case bool/2x3x4-all-keepdims
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg keepdims bool 1
out float64 1,1,1 : 3fdd555555555555
case bool/2x3x4-axes-keepdims
tol 0
in x bool 2,3,4 : 0 0 1 1 0 1 0 0 0 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : 3fe4000000000000 3fd0000000000000 3fe0000000000000
case bool/3x1-all
tol 0
in x bool 3,1 : 0 1 0
arg axis none
out float64 - : 3fd5555555555555
case bool/3x1-axis0
tol 0
in x bool 3,1 : 0 1 0
arg axis int 0
out float64 1 : 3fd5555555555555
case bool/3x1-axis1
tol 0
in x bool 3,1 : 0 1 0
arg axis int 1
out float64 3 : 0000000000000000 3ff0000000000000 0000000000000000
case bool/2x0x3-all
tol 0
in x bool 2,0,3 :
arg axis none
out float64 - : fff8000000000000
case bool/2x0x3-axis0
tol 0
in x bool 2,0,3 :
arg axis int 0
out float64 0,3 :
case bool/2x0x3-axis1
tol 0
in x bool 2,0,3 :
arg axis int 1
out float64 2,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case bool/2x0x3-axis2
tol 0
in x bool 2,0,3 :
arg axis int 2
out float64 2,0 :
case bool/2x0x3-axis1-keepdims
tol 0
in x bool 2,0,3 :
arg axis int 1
arg keepdims bool 1
out float64 2,1,3 : fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000 fff8000000000000
case bool/2x0x3-all-keepdims
tol 0
in x bool 2,0,3 :
arg keepdims bool 1
out float64 1,1,1 : fff8000000000000
case bool/2x0x3-axes-keepdims
tol 0
in x bool 2,0,3 :
arg axis ints 0,2
arg keepdims bool 1
out float64 1,0,1 :
case bool/scalar-all
tol 0
in x bool - : 0
arg axis none
out float64 - : 0000000000000000
"""
