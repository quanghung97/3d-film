typedef FilmVoiceAsset = ({String name, String url, int bytes, String sha256});
typedef FilmVoicePack = ({
  String version,
  String engine,
  List<FilmVoiceAsset> assets,
});

const _modelRevision = '74caa6228cad0175eeb29c163af794a9f95176de';
const _sourceRevision = '870251601de9276b480d0a0d9064f70b25e3bcb1';
const _vietnameseAssets = <FilmVoiceAsset>[
  (
    name: 'model.onnx',
    url:
        'https://huggingface.co/datmt24/tiny-voca-vi/resolve/$_modelRevision/onnx/tiny-voca-vi-v0.2.2-hnvocos-fp16.onnx',
    bytes: 14328012,
    sha256: '5364cbf35cd55d7546dce91d6d48b93a67c2bd2426bd952ab267362c07b8915c',
  ),
  (
    name: 'words.txt',
    url:
        'https://raw.githubusercontent.com/datmt/tiny-voca-vi/$_sourceRevision/src/tiny_voca_vi/en_lexicon.txt',
    bytes: 750523,
    sha256: '91031b4b6513ab1d1746e001528bf8103c1f772eb009c01d1395039cef52ccf6',
  ),
];

const _paradee =
    'https://huggingface.co/sahilmahendrakar/Paradee-8M-v1.3/resolve/b569f5efb789af5ba643a44af348427242ceb784';
const _paradeeSource =
    'https://raw.githubusercontent.com/sahilmahendrakar/paradee/2de547e45da92840a636c499eb0782e988be1e47/paradee/data';
const _chaowen =
    'https://huggingface.co/csukuangfj2/vits-piper-zh_CN-chaowen-medium-int8/resolve/19375e11252db7afffa04181e114adab3db4219b';
const _tinyJa =
    'https://huggingface.co/gachimoto/tiny-voca-ja/resolve/9b2305c81b9ca92ef8347eba473ea096c86f55c4';
const _ppaso =
    'https://huggingface.co/132262b/ppaso-tts-onnx-web/resolve/facd49e4b6fed1f7ea97ce09f5e9229408bc6103';

const _paradeeAssets = <FilmVoiceAsset>[
  (
    name: 'model.onnx',
    url: '$_paradee/onnx/paradee_int8.onnx',
    bytes: 8462503,
    sha256: 'f68ed87562d040693dd0dd34e99c11b35ca24294e2149b840503bd1f25a2199f',
  ),
  (
    name: 'config.json',
    url: '$_paradee/config.json',
    bytes: 2103,
    sha256: '021428dbdf35d2cc1d25f66e012ca2fef0439326eb3d60bea79955e223fdd713',
  ),
];

const _paradeeG2pAssets = <FilmVoiceAsset>[
  (
    name: 'g2p.onnx',
    url: '$_paradeeSource/g2p.onnx',
    bytes: 919774,
    sha256: '121609f7860de960e329b882695b46b208232af0b05f8a00918dbd91bc3c5be8',
  ),
  (
    name: 'g2p.json.gz',
    url: '$_paradeeSource/g2p.json.gz',
    bytes: 1176866,
    sha256: '021865a4b25641c47f110eec78d8f2bcab30dd8e5ebe6ca363e96624327234a5',
  ),
];

const _romanceAssets = <FilmVoiceAsset>[
  ..._paradeeAssets,
  ..._paradeeG2pAssets,
];

const _englishRoot = 'assets/film_web/voice_en';

/// The complete English Kitten Nano INT4 voice ships with the app.
const filmEnglishVoiceBundledAssets = <String, String>{
  'model.onnx': '$_englishRoot/model.onnx.gz',
  'vocab.json': '$_englishRoot/vocab.json',
  'eleanor.f32': '$_englishRoot/eleanor.f32.gz',
  'iris.f32': '$_englishRoot/iris.f32.gz',
  'vincent.f32': '$_englishRoot/vincent.f32.gz',
  'cmudict.json': '$_englishRoot/cmudict.json.gz',
  'g2p.onnx': '$_englishRoot/g2p.onnx.gz',
  'g2p.json.gz': '$_englishRoot/g2p.json.gz',
};

const _mandarinAssets = <FilmVoiceAsset>[
  (
    name: 'model.onnx',
    url: '$_chaowen/zh_CN-chaowen-medium.onnx',
    bytes: 18652796,
    sha256: 'd5ad252f165b26bcecb01759d07cc6cf4cf14045bac8752947a5fb35080c5e6b',
  ),
  (
    name: 'config.json',
    url: '$_chaowen/zh_CN-chaowen-medium.onnx.json',
    bytes: 2927,
    sha256: 'a6bb2caafa0645642f13cbf7e2f6fbbb16fded66e51109fc26d622f6472fa16f',
  ),
  (
    name: 'lexicon.txt',
    url: '$_chaowen/lexicon.txt',
    bytes: 2064505,
    sha256: '003e76f89fec389ec109b557f47cc315a1ac31a99091f0cc9d15949f9024416b',
  ),
];

const _japaneseAssets = <FilmVoiceAsset>[
  (
    name: 'model.onnx',
    url: '$_tinyJa/onnx/model.onnx',
    bytes: 21392532,
    sha256: '0ecb7542360d78e90a1571e9784c7b6474fbfde8cf43d8bbed12d54bfdb280c7',
  ),
  (
    name: 'config.json',
    url: '$_tinyJa/onnx/model.json',
    bytes: 1115,
    sha256: '5f7db2c04c56b27bf37a562dcd4c86c0016f666663618ba19ee99fd024eada03',
  ),
  (
    name: 'dict.jtd.gz',
    url:
        'https://huggingface.co/datasets/hdae/yomi-dict/resolve/ab847217c833593c3aec9875b9bfa6ff9789dc29/naist-jdic.jtd.gz',
    bytes: 6701992,
    sha256: '3471c891d60edefa5d9402e68091ba58373d6ddbf61682c71bd680f7566d98ba',
  ),
];

const _koreanAssets = <FilmVoiceAsset>[
  (
    name: 'text_encoder.onnx',
    url: '$_ppaso/onnx/text_encoder.onnx',
    bytes: 7578592,
    sha256: '4e70c06effb64c4fea53d0752e8fc1e01aa67c81bba4de3106b62c7a938886c9',
  ),
  (
    name: 'variance.onnx',
    url: '$_ppaso/onnx/variance.onnx',
    bytes: 2764945,
    sha256: 'dbb1fd58160dbc3040f2949cb615f9fe366b14fd1d0705d340f52d36625b1b16',
  ),
  (
    name: 'acoustic.onnx',
    url: '$_ppaso/onnx/acoustic.onnx',
    bytes: 5799129,
    sha256: 'd7f493a692e29d9058ff6cf9cb41b5ac46e14e20db65d783a937894d01494822',
  ),
  (
    name: 'vocoder.onnx',
    url: '$_ppaso/onnx/vocoder.onnx',
    bytes: 22001092,
    sha256: '55bbb30849de60aa3c0a47c6c9669bc9652a778f8281b85f346db4be5a20faad',
  ),
  (
    name: 'config.json',
    url: '$_ppaso/config.json',
    bytes: 1259,
    sha256: 'd0c098daa12421f36c158455a96e59a9e53830a816e2d82d1e5a536bc129b536',
  ),
  (
    name: 'phone_vocab.json',
    url: '$_ppaso/phone_vocab.json',
    bytes: 1627,
    sha256: '1d692c5f51cfa78ecc168d0a481cfb180e4ccff6045f3fdda451b9f9bc553364',
  ),
  (
    name: 'lexicon.json',
    url: '$_ppaso/lexicon.json',
    bytes: 1528654,
    sha256: 'c6f6a44a7210225095435acd27379f9031862c03fd51e134660693012235a160',
  ),
  (
    name: 'english.json',
    url: '$_ppaso/english.json',
    bytes: 3006784,
    sha256: 'be21620368a00122a505ed3ef2e857b1707e7f7a0185546ff633868fa006f106',
  ),
];

/// Downloads required by each Film voice. English is entirely bundled.
const filmVoicePacks = <String, FilmVoicePack>{
  'vi': (
    version: 'tiny-voca-vi-0.2.2',
    engine: 'tiny-voca-vi',
    assets: _vietnameseAssets,
  ),
  'en': (
    version: 'kitten-tts-2-nano-int4-en-1',
    engine: 'kitten-tts-2-nano-int4',
    assets: [],
  ),
  'es': (version: 'paradee-1.3-es', engine: 'paradee', assets: _romanceAssets),
  'fr': (version: 'paradee-1.3-fr', engine: 'paradee', assets: _romanceAssets),
  'zh': (
    version: 'piper-chaowen-int8-1',
    engine: 'piper-chaowen',
    assets: _mandarinAssets,
  ),
  'ja': (
    version: 'tiny-voca-ja-3',
    engine: 'tiny-voca-ja',
    assets: _japaneseAssets,
  ),
  'ko': (version: 'ppaso-web-1', engine: 'ppaso', assets: _koreanAssets),
};
