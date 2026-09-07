"""Offline regression cases for actual tooling contracts; no Figma credentials."""
from __future__ import annotations

import argparse
import json
import os
import shutil
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

from PIL import Image

SCRIPTS = Path(__file__).resolve().parents[1] / 'scripts'
sys.path.insert(0, str(SCRIPTS))
import compare_screenshots as diff
import convert_figma_tokens as converter
import figma_env
import export_figma_assets as exporter
import inventory_figma_components as inventory
import parse_figma_url as parser

MARKER = '// GENERATED CODE - DO NOT MODIFY BY HAND\n'


class ToolTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='figma-regression-')
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.pubspec = self.root / 'pubspec.yaml'
        self.pubspec.write_text('name: fixture\nflutter: {}\n')

    def cli(self, script, *args, cwd=None):
        return subprocess.run([sys.executable, str(SCRIPTS / script), *map(str, args)],
                              cwd=cwd, text=True, capture_output=True, timeout=20)

    def measure(self, color, tolerance=0):
        reference = Image.new('RGBA', (2, 2), (0, 0, 0, 255))
        actual = reference.copy()
        actual.putpixel((1, 1), color)
        reference.save(self.root / 'reference.png')
        actual.save(self.root / 'actual.png')
        result = self.cli('compare_screenshots.py', '--reference', self.root / 'reference.png',
                          '--actual', self.root / 'actual.png', '--output-dir', self.root / 'diff',
                          '--channel-tolerance', tolerance)
        self.assertEqual(result.returncode, 0, result.stderr)
        return json.loads((self.root / 'diff/metrics.json').read_text())

    def test_diff_identical(self):
        metric = self.measure((0, 0, 0, 255))
        self.assertEqual(metric['changed_pixels'], 0)
        self.assertIsNone(metric['raw_difference_bounding_box'])

    def test_diff_rgb_only(self):
        metric = self.measure((255, 0, 0, 255))
        self.assertEqual(metric['changed_pixels'], 1)
        self.assertEqual(metric['raw_difference_bounding_box'], [1, 1, 2, 2])

    def test_diff_alpha_only(self):
        metric = self.measure((0, 0, 0, 200))
        self.assertEqual(metric['changed_pixels'], 1)
        self.assertEqual(metric['raw_difference_bounding_box'], [1, 1, 2, 2])

    def test_diff_tolerance_boundary(self):
        metric = self.measure((8, 0, 0, 255), 8)
        self.assertEqual(metric['changed_pixels'], 0)
        self.assertEqual(metric['raw_difference_bounding_box'], [1, 1, 2, 2])
        self.assertIsNone(metric['tolerance_difference_bounding_box'])
        self.assertEqual(self.measure((9, 0, 0, 255), 8)['changed_pixels'], 1)

    def test_diff_mismatched_size(self):
        for name, size in [('reference', (2, 2)), ('actual', (3, 2))]:
            Image.new('RGB', size).save(self.root / f'{name}.png')
        result = self.cli('compare_screenshots.py', '--reference', self.root / 'reference.png',
                          '--actual', self.root / 'actual.png', '--output-dir', self.root / 'diff')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('Image sizes differ', result.stderr)
        self.assertFalse((self.root / 'diff/metrics.json').exists())

    def test_yaml_secret_asset_forms(self):
        secret = self.root / '.env.dev'
        for entry in ['.env.dev', '".env.dev"', "'.env.dev'", '.env.dev # comment',
                      './.env.dev', '{path: .env.dev, flavors: [dev]}', './']:
            with self.subTest(entry=entry):
                self.pubspec.write_text(f'flutter:\n  assets:\n    - {entry}\n')
                with self.assertRaises(ValueError):
                    figma_env.verify_not_flutter_asset(secret, self.root)

    def test_yaml_alias(self):
        self.pubspec.write_text('secret: &secret ".env.dev"\nflutter:\n  assets: [*secret]\n')
        with self.assertRaises(ValueError):
            figma_env.verify_not_flutter_asset(self.root / '.env.dev', self.root)

    def test_yaml_custom_secret_directory_and_symlink(self):
        secret = self.root / 'secrets/custom.env'
        secret.parent.mkdir(); secret.write_text('synthetic')
        for entry in ['secrets/', 'secrets/custom.env', 'alias.env']:
            if entry == 'alias.env':
                (self.root / entry).symlink_to(secret)
            self.pubspec.write_text(f'flutter:\n  assets: [{entry}]\n')
            with self.assertRaises(ValueError):
                figma_env.verify_not_flutter_asset(secret, self.root)

    def test_yaml_public_assets_allowed(self):
        self.pubspec.write_text('flutter:\n  assets: [.env, assets/images/]\n')
        figma_env.verify_not_flutter_asset(self.root / '.env.dev', self.root)

    def test_yaml_malformed_fails(self):
        self.pubspec.write_text('flutter: [')
        with self.assertRaises(ValueError):
            figma_env.verify_not_flutter_asset(self.root / '.env.dev', self.root)

    def test_token_parser_does_not_execute_shell(self):
        secret = self.root / '.env.dev'
        secret.write_text('FIGMA_API_KEY="$(echo synthetic)" # comment\n')
        self.assertEqual(figma_env.read_token(secret), '$(echo synthetic)')
        secret.write_text('FIGMA_API_KEY=a\nFIGMA_API_KEY=b\n')
        with self.assertRaises(ValueError):
            figma_env.read_token(secret)

    def test_token_prefers_dotenv_over_zshrc(self):
        env = self.root / '.env.dev'; env.write_text('FIGMA_API_KEY=project-test\n')
        shell = self.root / '.zshrc'; shell.write_text('export FIGMA_API_KEY="shell-test"; # comment\n')
        with patch.object(figma_env, 'verify_ignored'), patch.object(figma_env, 'flutter_root', return_value=self.root):
            self.assertEqual(figma_env.resolve_token(str(env), zshrc=shell), ('project-test', env.resolve()))

    def test_token_fallback_missing_empty_and_unrelated_dotenv(self):
        env = self.root / '.env.dev'
        shell = self.root / '.zshrc'; shell.write_text('export FIGMA_API_KEY="shell-test"; # comment\n')
        with patch.object(figma_env, 'flutter_root', return_value=self.root):
            for content in [None, 'OTHER=value\n', 'FIGMA_API_KEY=\n', 'FIGMA_API_KEY=""\n']:
                if content is not None:
                    env.write_text(content)
                self.assertEqual(figma_env.resolve_token(str(env), zshrc=shell), ('shell-test', shell.resolve()))

    def test_token_fails_when_both_sources_empty(self):
        with patch.object(figma_env, 'flutter_root', return_value=self.root):
            with self.assertRaisesRegex(ValueError, 'No FIGMA_API_KEY'):
                figma_env.resolve_token(str(self.root / '.env.dev'), zshrc=self.root / '.zshrc')

    def test_rejected_env_guard_does_not_fallback(self):
        env = self.root / '.env.dev'; env.write_text('FIGMA_API_KEY=project-test\n')
        shell = self.root / '.zshrc'; shell.write_text('FIGMA_API_KEY=shell-test\n')
        with patch.object(figma_env, 'verify_ignored', side_effect=ValueError('not ignored')):
            with self.assertRaisesRegex(ValueError, 'not ignored'):
                figma_env.resolve_token(str(env), zshrc=shell)

    def test_duplicate_assignment_does_not_fallback(self):
        env = self.root / '.env.dev'; env.write_text('FIGMA_API_KEY=one\nFIGMA_API_KEY=two\n')
        shell = self.root / '.zshrc'; shell.write_text('FIGMA_API_KEY=shell-test\n')
        with self.assertRaises(ValueError):
            figma_env.resolve_token(str(env), zshrc=shell)

    def test_zshrc_does_not_execute_commands(self):
        shell = self.root / '.zshrc'
        marker = self.root / 'executed'
        shell.write_text(f'touch {marker}\nexport FIGMA_API_KEY="shell-test"\n')
        with patch.object(figma_env, 'flutter_root', return_value=self.root):
            self.assertEqual(figma_env.resolve_token(str(self.root / '.env.dev'), zshrc=shell)[0], 'shell-test')
            self.assertFalse(marker.exists())
            shell.write_text('export FIGMA_API_KEY="$(echo secret)"\n')
            with self.assertRaisesRegex(ValueError, 'shell expressions'):
                figma_env.resolve_token(str(self.root / '.env.dev'), zshrc=shell)

    def test_env_root_standalone_and_monorepo(self):
        subprocess.run(['git', 'init', '-q', str(self.root)], check=True)
        secret = self.root / '.env.dev'; secret.write_text('FIGMA_API_KEY=synthetic\n')
        (self.root / '.gitignore').write_text('.env.dev\n')
        result = self.cli('figma_env.py', cwd=self.root)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), str(secret.resolve()))
        mobile = self.root / 'mobile'; mobile.mkdir()
        (mobile / 'pubspec.yaml').write_text('name: mobile\n')
        (mobile / '.env.dev').write_text('FIGMA_API_KEY=synthetic\n')
        result = self.cli('figma_env.py', cwd=self.root)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), str((mobile / '.env.dev').resolve()))

    def test_fetch_rejects_bundled_secret_before_curl(self):
        subprocess.run(['git', 'init', '-q', str(self.root)], check=True)
        (self.root / '.gitignore').write_text('.env.dev\n')
        (self.root / '.env.dev').write_text('FIGMA_API_KEY=synthetic-audit-only\n')
        self.pubspec.write_text('flutter:\n  assets: [".env.dev"]\n')
        result = subprocess.run(['bash', str(SCRIPTS / 'fetch_figma_node.sh'), '--file-key', 'fixture',
                                 '--node-id', '1:1', '--output', str(self.root / 'node.json')],
                                cwd=self.root, text=True, capture_output=True, timeout=20)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('Flutter asset', result.stderr)
        self.assertNotIn('synthetic-audit-only', result.stdout + result.stderr)
        self.assertFalse((self.root / 'node.json').exists())

    def fetch_with_fake_curl(self, response):
        subprocess.run(['git', 'init', '-q', str(self.root)], check=True)
        (self.root / '.gitignore').write_text('.env.dev\n')
        (self.root / '.env.dev').write_text('FIGMA_API_KEY=synthetic-audit-only\n')
        (self.root / 'response.json').write_text(json.dumps(response))
        executable = self.root / 'bin/curl'; executable.parent.mkdir()
        executable.write_text('#!' + sys.executable + '\n' +
            'import pathlib,sys\n'
            'args=sys.argv[1:]\n'
            'header=pathlib.Path(args[args.index("-H")+1][1:])\n'
            'assert header.stat().st_mode & 0o777 == 0o600\n'
            'assert header.read_text().startswith("X-Figma-Token: synthetic")\n'
            'pathlib.Path("header_path.txt").write_text(str(header))\n'
            'pathlib.Path(args[args.index("-o")+1]).write_text(pathlib.Path("response.json").read_text())\n'
            'pathlib.Path(args[args.index("-D")+1]).write_text("HTTP/1.1 200 OK")\n'
            'print("200", end="")\n')
        executable.chmod(0o700)
        result = subprocess.run(['bash', str(SCRIPTS / 'fetch_figma_node.sh'), '--file-key', 'fixture',
                                 '--node-id', '1:1', '--output', str(self.root / 'node.json')],
                                cwd=self.root, env={**os.environ, 'PATH': str(executable.parent) + os.pathsep + os.environ['PATH']},
                                capture_output=True, text=True, timeout=20)
        self.assertNotIn('synthetic-audit-only', result.stdout + result.stderr)
        self.assertFalse(Path((self.root / 'header_path.txt').read_text()).exists())
        return result

    def test_fetch_success_uses_private_header_and_validates_node(self):
        response = {'nodes': {'1:1': {'document': {'id': '1:1'}}}}
        result = self.fetch_with_fake_curl(response)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads((self.root / 'node.json').read_text()), response)

    def test_fetch_missing_node_is_not_success(self):
        result = self.fetch_with_fake_curl({'nodes': {'1:1': None}})
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.root / 'node.json').exists())

    def node_report(self, metadata, children=None):
        node = {'id': '1:1', 'type': 'FRAME', 'name': 'Screen', 'children': children or [
            {'id': '1:2', 'type': 'INSTANCE', 'name': 'Button', 'componentId': '2:1'}]}
        return inventory.build_report(node, {'1:1': node}, metadata, {}, 5)

    def test_inventory_unknown_not_complete(self):
        report, ids = self.node_report({})
        self.assertEqual(ids, [])
        self.assertIn('UNRESOLVED', report)
        self.assertNotIn('closure is complete', report)

    def test_inventory_local_and_set_fetch(self):
        _, ids = self.node_report({'2:1': {'remote': False, 'componentSetId': '2:0'}})
        self.assertEqual(ids, ['2:0', '2:1'])

    def test_inventory_remote_not_fetched_locally(self):
        report, ids = self.node_report({'2:1': {'remote': True}})
        self.assertEqual(ids, [])
        self.assertIn('remote', report)

    def test_inventory_unknown_swap(self):
        report, ids = self.node_report({'2:1': {'remote': True}}, [{
            'id': '1:2', 'type': 'INSTANCE', 'name': 'Button', 'componentId': '2:1',
            'componentProperties': {'Icon': {'type': 'INSTANCE_SWAP', 'value': '3:1'}}}])
        self.assertEqual(ids, [])
        self.assertIn('UNRESOLVED', report)
        self.assertIn('3:1', report)

    def api_fixture(self):
        return {'meta': {'variableCollections': {'c': {'name': 'Theme', 'defaultModeId': 'm1',
            'modes': [{'modeId': 'm1', 'name': 'Light'}, {'modeId': 'm2', 'name': 'Dark'}]}},
            'variables': {'v': {'id': 'v', 'name': 'surface/card', 'variableCollectionId': 'c',
                'resolvedType': 'COLOR', 'valuesByMode': {'m1': {'r': 1, 'g': 1, 'b': 1},
                                                       'm2': {'r': 0, 'g': 0, 'b': 0}}}}}}

    def test_modes_are_selected_per_folder(self):
        source = self.root / 'tokens.json'; source.write_text(json.dumps(self.api_fixture()))
        args = argparse.Namespace(mode=None, collection=[], skip_unsupported=False)
        light, _ = converter.render_inputs(args, [source], folder_mode='light')
        dark, _ = converter.render_inputs(args, [source], folder_mode='dark')
        self.assertEqual(light[0].expression, 'Color(0xFFFFFFFF)')
        self.assertEqual(dark[0].expression, 'Color(0xFF000000)')

    def test_ambiguous_mode_fails(self):
        data = self.api_fixture()
        with self.assertRaises(converter.ConversionError):
            converter.figma_variable_tokens(data, None, [], folder_mode='missing')

    def test_alias_cycle_fails(self):
        with self.assertRaises(converter.ConversionError):
            converter.resolve_tokens([converter.Token('a', 'color', '{b}'),
                                      converter.Token('b', 'color', '{a}')], {})

    def test_output_collision_preflight_leaves_all_files(self):
        first = self.root / 'app_colors.g.dart'; second = self.root / 'app_theme.g.dart'
        first.write_text(MARKER + 'old'); second.write_text('// handwritten')
        with self.assertRaises(converter.ConversionError):
            converter.commit_outputs({first: MARKER + 'new', second: MARKER + 'new'}, None)
        self.assertEqual(first.read_text(), MARKER + 'old')
        self.assertEqual(second.read_text(), '// handwritten')

    def test_formatter_failure_preserves_outputs(self):
        target = self.root / 'token.g.dart'; target.write_text(MARKER + 'old')
        with patch.object(converter, 'format_generated_dart', side_effect=converter.ConversionError('format')):
            with self.assertRaises(converter.ConversionError):
                converter.commit_outputs({target: MARKER + 'new'}, None)
        self.assertEqual(target.read_text(), MARKER + 'old')

    def test_commit_failure_rolls_back_previous_replacement(self):
        a = self.root / 'a.g.dart'; b = self.root / 'b.g.dart'
        a.write_text(MARKER + 'old-a'); b.write_text(MARKER + 'old-b')
        real_replace = os.replace
        def replace(source, destination):
            if destination == b:
                raise OSError('synthetic commit failure')
            return real_replace(source, destination)
        with patch.object(converter, 'format_generated_dart'), patch.object(converter.os, 'replace', side_effect=replace):
            with self.assertRaises(OSError):
                converter.commit_outputs({a: MARKER + 'new-a', b: MARKER + 'new-b'}, None)
        self.assertEqual(a.read_text(), MARKER + 'old-a')
        self.assertEqual(b.read_text(), MARKER + 'old-b')

    def test_screenutil_preflight(self):
        target = self.root / 'token.g.dart'
        with self.assertRaises(converter.ConversionError):
            converter.commit_outputs({target: MARKER + "import 'package:flutter_screenutil_plus/x.dart';"}, self.root)
        self.assertFalse(target.exists())

    def test_summary_without_bindings_or_manifest(self):
        node = self.root / 'node.json'
        node.write_text(json.dumps({'nodes': {'1:1': {'document': {'id': '1:1', 'type': 'FRAME'}}}}))
        result = self.cli('summarize_figma_node.py', '--input', node, '--node-id', '1:1', '--output', self.root / 'report.md')
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_commit_success_removes_only_owned_obsolete(self):
        old = self.root / 'obsolete.g.dart'; old.write_text(MARKER + 'old')
        new = self.root / 'new.g.dart'
        with patch.object(converter, 'format_generated_dart'):
            converter.commit_outputs({new: MARKER + 'new'}, None, {old})
        self.assertFalse(old.exists())
        self.assertEqual(new.read_text(), MARKER + 'new')

    def test_invalid_manifest_prevents_dart_replacement(self):
        dart = self.root / 'token.g.dart'; dart.write_text(MARKER + 'old')
        manifest = self.root / 'manifest.json'; manifest.write_text('{}')
        with self.assertRaises(converter.ConversionError):
            converter.commit_outputs({dart: MARKER + 'new', manifest: '{}'}, None)
        self.assertEqual(dart.read_text(), MARKER + 'old')

    def test_screenutil_init_required(self):
        self.pubspec.write_text('dependencies:\n  flutter_screenutil_plus: any\n')
        with self.assertRaisesRegex(converter.ConversionError, 'Initialize ScreenUtilPlusInit'):
            converter.commit_outputs({self.root / 'token.g.dart': MARKER +
                "import 'package:flutter_screenutil_plus/x.dart';"}, self.root)

    def test_single_mode_collection_with_multimode_theme(self):
        data = self.api_fixture()
        data['meta']['variableCollections']['spacing'] = {'defaultModeId': 'default'}
        data['meta']['variables']['space'] = {'id': 'space', 'name': 'spacing/small',
            'variableCollectionId': 'spacing', 'resolvedType': 'FLOAT', 'valuesByMode': {'default': 8}}
        values, _ = converter.figma_variable_tokens(data, None, [], folder_mode='dark')
        self.assertEqual(next(t.value for t in values if t.source_id == 'space'), 8)
        self.assertEqual(next(t.value for t in values if t.source_id == 'v')['r'], 0)

    @unittest.skipUnless(shutil.which('dart'), 'Dart formatter is not available')
    def test_converter_cli_custom_paths_and_repeatability(self):
        for folder in ['input_light', 'input_dark']:
            source = self.root / 'tool/figma_tokens' / folder / 'tokens.json'
            source.parent.mkdir(parents=True)
            source.write_text(json.dumps(self.api_fixture()))
        arguments = ['--flutter-root', self.root, '--output-dir', 'custom/tokens',
                     '--theme-output-dir', 'custom/themes', '--light-mode', 'm1', '--dark-mode', 'm2']
        result = self.cli('convert_figma_tokens.py', *arguments)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('0xFF000000', (self.root / 'custom/tokens/app_token_dark_colors.g.dart').read_text())
        self.assertIn("../tokens/app_token_dark_colors.g.dart", (self.root / 'custom/themes/app_colors.g.dart').read_text())
        before = {p.relative_to(self.root): p.read_bytes() for p in self.root.rglob('*.g.dart')}
        result = self.cli('convert_figma_tokens.py', *arguments)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(before, {p.relative_to(self.root): p.read_bytes() for p in self.root.rglob('*.g.dart')})

    def test_missing_dark_folder_preserves_output(self):
        light = self.root / 'tool/figma_tokens/input_light/tokens.json'
        light.parent.mkdir(parents=True); light.write_text(json.dumps(self.api_fixture()))
        old = self.root / 'lib/core/design_system/tokens/generated/app_token_old.g.dart'
        old.parent.mkdir(parents=True); old.write_text(MARKER + 'old')
        result = self.cli('convert_figma_tokens.py', '--flutter-root', self.root)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(old.read_text(), MARKER + 'old')

    def prepare_theme_generation(self):
        for folder in ['input_light', 'input_dark']:
            source = self.root / 'tool/figma_tokens' / folder / 'tokens.json'
            source.parent.mkdir(parents=True)
            source.write_text(json.dumps(self.api_fixture()))

    @unittest.skipUnless(shutil.which('dart'), 'Dart formatter is not available')
    def test_default_theme_scaffold_preserves_customization_and_cleans_legacy(self):
        self.prepare_theme_generation()
        legacy = self.root / 'lib/core/design_system/theme/generated/app_theme.g.dart'
        legacy.parent.mkdir(parents=True)
        legacy.write_text(MARKER + 'old')
        result = self.cli('convert_figma_tokens.py', '--flutter-root', self.root)
        self.assertEqual(result.returncode, 0, result.stderr)
        theme_dir = self.root / 'lib/core/theme'
        self.assertIn('generated.AppTheme.light', (theme_dir / 'app_theme.dart').read_text())
        self.assertIn('extension AppColorsContext', (theme_dir / 'app_colors.dart').read_text())
        self.assertIn('ThemeExtension<AppColors>', (theme_dir / 'app_colors.dart').read_text())
        self.assertNotIn("export 'generated/", (theme_dir / 'app_colors.dart').read_text())
        self.assertTrue((theme_dir / 'generated/app_theme.g.dart').exists())
        self.assertIn('../../design_system/tokens/generated/',
                      (theme_dir / 'generated/app_colors.g.dart').read_text())
        self.assertFalse(legacy.exists())
        handwritten = theme_dir / 'app_theme.dart'
        handwritten.write_text('// custom theme configuration\n')
        before = {p.relative_to(self.root): p.read_bytes() for p in self.root.rglob('*.dart')}
        result = self.cli('convert_figma_tokens.py', '--flutter-root', self.root)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(before, {p.relative_to(self.root): p.read_bytes() for p in self.root.rglob('*.dart')})

    def test_theme_migration_refuses_to_delete_handwritten_legacy_file(self):
        self.prepare_theme_generation()
        legacy = self.root / 'lib/core/design_system/theme/generated/app_theme.g.dart'
        legacy.parent.mkdir(parents=True)
        legacy.write_text('// handwritten legacy theme\n')
        result = self.cli('convert_figma_tokens.py', '--flutter-root', self.root)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('non-generated', result.stderr)
        self.assertEqual(legacy.read_text(), '// handwritten legacy theme\n')
        self.assertFalse((self.root / 'lib/core/theme/app_theme.dart').exists())

    def test_theme_migration_requires_existing_legacy_imports_to_be_updated(self):
        self.prepare_theme_generation()
        legacy = self.root / 'lib/core/design_system/theme/generated/app_theme.g.dart'
        legacy.parent.mkdir(parents=True)
        legacy.write_text(MARKER + 'old')
        facade = self.root / 'lib/core/theme/app_theme.dart'
        facade.parent.mkdir(parents=True)
        facade.write_text("import '../design_system/theme/generated/app_theme.g.dart';\n")
        result = self.cli('convert_figma_tokens.py', '--flutter-root', self.root)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('legacy theme imports', result.stderr)
        self.assertEqual(legacy.read_text(), MARKER + 'old')

    def test_macos_empty_ca_store_uses_system_bundle(self):
        with patch.object(exporter.ssl, 'create_default_context') as create, patch.object(exporter.sys, 'platform', 'darwin'), patch.dict(os.environ, {}, clear=True), patch.object(Path, 'is_file', return_value=True):
            context = create.return_value
            context.cert_store_stats.return_value = {'x509_ca': 0}
            self.assertIs(exporter.tls_context(), context)
            context.load_verify_locations.assert_called_once_with(cafile='/etc/ssl/cert.pem')

    def test_explicit_ca_configuration_is_preserved(self):
        with patch.object(exporter.ssl, 'create_default_context') as create, patch.object(exporter.sys, 'platform', 'darwin'), patch.dict(os.environ, {'SSL_CERT_FILE': '/custom/ca.pem'}):
            context = create.return_value
            context.cert_store_stats.return_value = {'x509_ca': 0}
            exporter.tls_context()
            context.load_verify_locations.assert_not_called()

    def test_url_parser(self):
        self.assertEqual(parser.parse_figma_url('https://www.figma.com/design/abc/Test?node-id=12-34'), ('abc', '12:34'))
        with self.assertRaises(ValueError):
            parser.parse_figma_url('https://example.com/design/abc?node-id=12-34')


if __name__ == '__main__':
    unittest.main()
