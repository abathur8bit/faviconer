import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import '../lib/version.dart';
import 'package:image/image.dart' as img;

const List<int> _faviconPngSizes = [16, 32, 48, 64];
const int _appleTouchIconSize = 180;
const int _android192Size = 192;
const int _android512Size = 512;

bool get isCompiledExecutable {
  final exe = Platform.resolvedExecutable.toLowerCase();
  return !exe.endsWith('dart') && !exe.endsWith('dart.exe');
}

bool get isRunningFromDartRun => !isCompiledExecutable;

String executable = 'faviconer';  //default to an executable

void main(List<String> arguments) {
  final parser = ArgParser()
    ..addOption(
      'input',
      abbr: 'i',
      help: 'Source image path (.png, .jpg, .jpeg, .webp, or .ico for --list-ico)',
    )
    ..addOption(
      'output-dir',
      abbr: 'o',
      defaultsTo: '.',
      help: 'Directory to write generated files into',
    )
    ..addOption(
      'name',
      abbr: 'n',
      defaultsTo: 'favicon',
      help: 'Base filename for favicon outputs',
    )
    ..addFlag(
      'trim-transparent',
      defaultsTo: false,
      help: 'Trim transparent edges before resizing',
    )
    ..addFlag(
      'crop-square',
      defaultsTo: false,
      help: 'Crop to a square instead of fitting inside a transparent square',
    )
    ..addOption(
      'background',
      defaultsTo: 'transparent',
      help: 'Background color: transparent or hex like FFFFFF / FFFFFFFF',
    )
    ..addFlag(
      'manifest',
      defaultsTo: true,
      help: 'Generate site.webmanifest',
    )
    ..addOption(
      'app-name',
      defaultsTo: 'App',
      help: 'Name used in site.webmanifest',
    )
    ..addOption(
      'theme-color',
      defaultsTo: '#ffffff',
      help: 'Theme color used in site.webmanifest',
    )
    ..addOption(
      'background-color',
      defaultsTo: '#ffffff',
      help: 'Background color used in site.webmanifest',
    )
    ..addFlag(
      'list-ico',
      defaultsTo: false,
      help: 'List the images stored inside an existing .ico file',
    )
    ..addFlag(
      'help',
      abbr: 'h',
      negatable: false,
      help: 'Show usage',
    );

  ArgResults args;
  try {
    args = parser.parse(arguments);
  } on FormatException catch (e) {
    stderr.writeln('Argument error: ${e.message}');
    stderr.writeln('');
    _printUsage(parser);
    exitCode = 64;
    return;
  }

  if (args['help'] as bool) {
    _printUsage(parser);
    return;
  }

  final inputPath = (args['input'] as String?)?.trim();
  if (inputPath == null || inputPath.isEmpty) {
    stderr.writeln('Missing required --input argument.');
    stderr.writeln('');
    _printUsage(parser);
    exitCode = 64;
    return;
  }

  final inputFile = File(inputPath);
  if (!inputFile.existsSync()) {
    stderr.writeln('Input file not found: $inputPath');
    exitCode = 66;
    return;
  }

  final listIco = args['list-ico'] as bool;
  if (listIco) {
    _listIcoContents(inputFile);
    return;
  }

  final outputDirPath = args['output-dir'] as String;
  final baseName = args['name'] as String;
  final trimTransparent = args['trim-transparent'] as bool;
  final cropSquare = args['crop-square'] as bool;
  final manifest = args['manifest'] as bool;
  final appName = args['app-name'] as String;
  final themeColor = args['theme-color'] as String;
  final backgroundColorManifest = args['background-color'] as String;
  final backgroundSpec = args['background'] as String;

  final outputDir = Directory(outputDirPath);
  outputDir.createSync(recursive: true);

  final bytes = inputFile.readAsBytesSync();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    stderr.writeln(
      'Unable to decode image. Supported input: PNG, JPEG, WebP.',
    );
    exitCode = 65;
    return;
  }

  img.Image source = decoded;

  if (trimTransparent) {
    source = img.trim(source, mode: img.TrimMode.transparent);
  }

  final bg = _parseBackground(backgroundSpec);

  for (final size in _faviconPngSizes) {
    final image = _buildIcon(
      source: source,
      size: size,
      cropSquare: cropSquare,
      background: bg,
    );
    final file = File('${outputDir.path}/$baseName-${size}x$size.png');
    file.writeAsBytesSync(img.encodePng(image));
    stdout.writeln('Wrote ${file.path}');
  }

  final icoImage = _buildMultiFrameIcoImage(
    source: source,
    cropSquare: cropSquare,
    background: bg,
  );
  final icoFile = File('${outputDir.path}/$baseName.ico');
  icoFile.writeAsBytesSync(img.encodeIco(icoImage));
  stdout.writeln('Wrote ${icoFile.path}');

  final appleTouch = _buildIcon(
    source: source,
    size: _appleTouchIconSize,
    cropSquare: cropSquare,
    background: bg,
  );
  final appleFile = File('${outputDir.path}/apple-touch-icon.png');
  appleFile.writeAsBytesSync(img.encodePng(appleTouch));
  stdout.writeln('Wrote ${appleFile.path}');

  final android192 = _buildIcon(
    source: source,
    size: _android192Size,
    cropSquare: cropSquare,
    background: bg,
  );
  final android192File =
  File('${outputDir.path}/android-chrome-192x192.png');
  android192File.writeAsBytesSync(img.encodePng(android192));
  stdout.writeln('Wrote ${android192File.path}');

  final android512 = _buildIcon(
    source: source,
    size: _android512Size,
    cropSquare: cropSquare,
    background: bg,
  );
  final android512File =
  File('${outputDir.path}/android-chrome-512x512.png');
  android512File.writeAsBytesSync(img.encodePng(android512));
  stdout.writeln('Wrote ${android512File.path}');

  if (manifest) {
    final manifestFile = File('${outputDir.path}/site.webmanifest');
    manifestFile.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'name': appName,
        'short_name': appName,
        'icons': [
          {
            'src': '/android-chrome-192x192.png',
            'sizes': '192x192',
            'type': 'image/png',
          },
          {
            'src': '/android-chrome-512x512.png',
            'sizes': '512x512',
            'type': 'image/png',
          },
        ],
        'theme_color': themeColor,
        'background_color': backgroundColorManifest,
        'display': 'standalone',
      }),
    );
    stdout.writeln('Wrote ${manifestFile.path}');
  }
}

img.Image _buildIcon({
  required img.Image source,
  required int size,
  required bool cropSquare,
  required img.Color background,
}) {
  if (cropSquare) {
    return img.copyResizeCropSquare(
      source,
      size: size,
      interpolation: img.Interpolation.average,
    );
  }

  final canvas = img.Image(
    width: size,
    height: size,
    numChannels: 4,
  );

  img.fill(canvas, color: background);

  final resized = img.copyResize(
    source,
    width: size,
    height: size,
    maintainAspect: true,
    backgroundColor: background,
    interpolation: img.Interpolation.average,
  );

  img.compositeImage(canvas, resized, center: true);
  return canvas;
}

img.Color _parseBackground(String value) {
  final v = value.trim();
  if (v.toLowerCase() == 'transparent') {
    return img.ColorRgba8(0, 0, 0, 0);
  }

  var hex = v.replaceFirst('#', '');
  if (hex.length == 6) {
    final r = int.parse(hex.substring(0, 2), radix: 16);
    final g = int.parse(hex.substring(2, 4), radix: 16);
    final b = int.parse(hex.substring(4, 6), radix: 16);
    return img.ColorRgba8(r, g, b, 255);
  }

  if (hex.length == 8) {
    final r = int.parse(hex.substring(0, 2), radix: 16);
    final g = int.parse(hex.substring(2, 4), radix: 16);
    final b = int.parse(hex.substring(4, 6), radix: 16);
    final a = int.parse(hex.substring(6, 8), radix: 16);
    return img.ColorRgba8(r, g, b, a);
  }

  throw FormatException(
    'Invalid --background value. Use transparent, RRGGBB, or RRGGBBAA.',
  );
}

void _printUsage(ArgParser parser) {
  if(isRunningFromDartRun) {
    executable = "dart run bin/faviconer.dart"; //running from dart, not an executable
  }
  stdout.writeln('Generate favicon, app icons, and a web manifest.');
  stdout.writeln('Version $appVersion');
  stdout.writeln('');
  stdout.writeln('Homepage: https://weatheredhiker.com/pages/faviconer.html');
  stdout.writeln('Source  : https://github.com/abathur8bit/faviconer');
  stdout.writeln('Issues  : https://github.com/abathur8bit/faviconer/issues');
  stdout.writeln('');
  stdout.writeln(
    'Usage: $executable --input <file> [options]',
  );
  stdout.writeln('');
  stdout.writeln(parser.usage);
  stdout.writeln('');
  stdout.writeln('Examples:');
  stdout.writeln(
    '  $executable --input logo.webp --output-dir build/icons --app-name "Your app"',
  );
  stdout.writeln(
    '  $executable --input logo.png --crop-square --background FFFFFF',
  );

  print("\nSuggested favicon entries in html:");
  print(
    """<link rel="icon" type="image/png" sizes="16x16" href="/favicon-16x16.png">
<link rel="icon" type="image/png" sizes="32x32" href="/favicon-32x32.png">
<link rel="icon" type="image/png" sizes="48x48" href="/favicon-48x48.png">
<link rel="icon" type="image/png" sizes="64x64" href="/favicon-64x64.png">
<link rel="icon" href="/favicon.ico">
<link rel="apple-touch-icon" sizes="180x180" href="/apple-touch-icon.png">
<link rel="manifest" href="/site.webmanifest">""");
}

void _listIcoContents(File icoFile) {
  final bytes = icoFile.readAsBytesSync();

  final info = img.IcoInfo.read(img.InputBuffer(bytes));
  if (info == null) {
    stderr.writeln('File is not a valid ICO: ${icoFile.path}');
    exitCode = 65;
    return;
  }

  stdout.writeln('ICO file: ${icoFile.path}');
  stdout.writeln('Type: ${info.type}');
  stdout.writeln('Canvas: ${info.width}x${info.height}');
  stdout.writeln('Frames: ${info.numFrames}');
  stdout.writeln('');

  for (var i = 0; i < info.images.length; i++) {
    final frameInfo = info.images[i];
    final decoded = img.decodeIco(bytes, frame: i);

    final decodedSize = decoded == null
        ? 'unknown'
        : '${decoded.width}x${decoded.height}';

    stdout.writeln(
      '[${i + 1}] '
          'stored=${frameInfo.width}x${frameInfo.height} '
          'bits=${frameInfo.bitsPerPixel} '
          'bytes=${frameInfo.bytesSize} '
          'decoded=$decodedSize',
    );
  }
}

img.Image _buildMultiFrameIcoImage({
  required img.Image source,
  required bool cropSquare,
  required img.Color background,
}) {
  final icon16 = _buildIcon(
    source: source,
    size: 16,
    cropSquare: cropSquare,
    background: background,
  );

  final icon32 = _buildIcon(
    source: source,
    size: 32,
    cropSquare: cropSquare,
    background: background,
  );

  final icon48 = _buildIcon(
    source: source,
    size: 48,
    cropSquare: cropSquare,
    background: background,
  );

  final icon64 = _buildIcon(
    source: source,
    size: 64,
    cropSquare: cropSquare,
    background: background,
  );

  icon16.addFrame(icon32);
  icon16.addFrame(icon48);
  icon16.addFrame(icon64);

  return icon16;
}