#!/usr/bin/env node

/**
 * Render Mermaid diagrams from a skill's SKILL.md to SVG files.
 *
 * Usage:
 *   ./scripts/render-mermaid.js <skill-directory>
 *   ./scripts/render-mermaid.js <skill-directory> --combine
 *
 * Extracts all ```mermaid blocks from SKILL.md.
 * If Mermaid CLI is installed, renders SVG files. Otherwise, writes .mmd source
 * files so they can be previewed in Markdown tools that support Mermaid.
 *
 * Optional renderer:
 *   npm install -g @mermaid-js/mermaid-cli
 */

const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

function extractMermaidBlocks(markdown) {
  const blocks = [];
  const regex = /```mermaid\r?\n([\s\S]*?)```/g;
  let match;

  while ((match = regex.exec(markdown)) !== null) {
    const content = match[1].trim();
    blocks.push({
      name: `diagram_${blocks.length + 1}`,
      content,
    });
  }

  return blocks;
}

function commandExists(command) {
  const checker = process.platform === 'win32' ? 'where' : 'which';
  try {
    execFileSync(checker, [command], { stdio: 'ignore' });
    return true;
  } catch {
    return false;
  }
}

function renderWithMermaidCli(inputPath, outputPath) {
  execFileSync('mmdc', ['-i', inputPath, '-o', outputPath], {
    stdio: 'inherit',
  });
}

function writeBlock(outputDir, block, canRender) {
  const sourcePath = path.join(outputDir, `${block.name}.mmd`);
  fs.writeFileSync(sourcePath, `${block.content}\n`);

  if (!canRender) {
    console.log(`  Source: ${block.name}.mmd`);
    return;
  }

  const outputPath = path.join(outputDir, `${block.name}.svg`);
  renderWithMermaidCli(sourcePath, outputPath);
  console.log(`  Rendered: ${block.name}.svg`);
}

function writeCombinedMarkdown(outputDir, blocks, skillName) {
  const content = blocks
    .map((block, index) => [
      `## ${skillName} Diagram ${index + 1}`,
      '',
      '```mermaid',
      block.content,
      '```',
      '',
    ].join('\n'))
    .join('\n');

  const outputPath = path.join(outputDir, `${skillName}_combined.md`);
  fs.writeFileSync(outputPath, content);
  console.log(`  Combined preview: ${path.basename(outputPath)}`);
}

function main() {
  const args = process.argv.slice(2);
  const combine = args.includes('--combine');
  const skillDirArg = args.find((arg) => !arg.startsWith('--'));

  if (!skillDirArg) {
    console.error('Usage: scripts/render-mermaid.js <skill-directory> [--combine]');
    console.error('');
    console.error('Options:');
    console.error('  --combine    Write one Markdown preview with all diagrams');
    console.error('');
    console.error('Example:');
    console.error('  ./scripts/render-mermaid.js ../subagent-driven-development');
    console.error('  ./scripts/render-mermaid.js ../subagent-driven-development --combine');
    process.exit(1);
  }

  const skillDir = path.resolve(skillDirArg);
  const skillFile = path.join(skillDir, 'SKILL.md');
  const skillName = path.basename(skillDir).replace(/-/g, '_');

  if (!fs.existsSync(skillFile)) {
    console.error(`Error: ${skillFile} not found`);
    process.exit(1);
  }

  const markdown = fs.readFileSync(skillFile, 'utf-8');
  const blocks = extractMermaidBlocks(markdown);

  if (blocks.length === 0) {
    console.log('No ```mermaid blocks found in', skillFile);
    process.exit(0);
  }

  console.log(`Found ${blocks.length} diagram(s) in ${path.basename(skillDir)}/SKILL.md`);

  const outputDir = path.join(skillDir, 'diagrams');
  fs.mkdirSync(outputDir, { recursive: true });

  const canRender = commandExists('mmdc');
  if (!canRender) {
    console.log('Mermaid CLI not found. Writing .mmd source files only.');
  }

  for (const block of blocks) {
    writeBlock(outputDir, block, canRender);
  }

  if (combine) {
    writeCombinedMarkdown(outputDir, blocks, skillName);
  }

  console.log(`\nOutput: ${outputDir}/`);
}

main();
