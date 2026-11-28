// Complete, owner-authorized icon pairs from scoped read-only snapshots.
// The original baseline snapshot and its identity mapping remain immutable.
const fs = require('node:fs');
const path = require('node:path');
const { root, output, hash, json } = require('./assemble_icons_snapshot.cjs');

function supplements(check = false) {
  const list = JSON.parse(fs.readFileSync(path.join(root, 'design/icons/supplements.json')));
  const concepts = [], versions = [];
  for (const identity of list) {
    const dir = identity.snapshot;
    const evidence = JSON.parse(fs.readFileSync(path.join(root, dir, 'evidence/pair.json')));
    const proof = JSON.parse(fs.readFileSync(path.join(root, dir, 'validation.json')));
    const key = `icon.${identity.id}`;
    const rows = evidence.icons;
    if (rows.length !== 2 || new Set(rows.map(r => r.setName)).size !== 2 ||
        !rows.every(r => ['Fill', 'Outline'].includes(r.setName))) {
      throw Error('Incomplete or ambiguous supplement: ' + key);
    }
    for (const row of rows) {
      const normalized = row.name.replace(/[\u200B-\u200F\u2060-\u206F\uFEFF]/g, '');
      if (normalized !== `Icon=${identity.rawName}` || !row.svg.startsWith('<svg ')) {
        throw Error('Supplement source name/export mismatch: ' + row.id);
      }
      const style = row.setName.toLowerCase();
      const rendered = proof.versions[row.id];
      if (rendered?.sha256 !== hash(row.svg) || rendered.rendered !== true || rendered.nonempty !== true) {
        throw Error('Supplement renderer proof missing or stale: ' + row.id);
      }
      const file = `icons/${style}/${identity.id}.svg`;
      output(`${dir}/${file}`, row.svg, check);
      const features = [...new Set([...row.svg.matchAll(/<([a-zA-Z][\w:-]*)\b/g)].map(m => m[1]))].sort();
      const colors = [...new Set([...row.svg.matchAll(/(?:fill|stroke)="([^"]+)"/g)].map(m => m[1]).filter(c => c !== 'none'))].sort();
      const complex = features.some(t => ['linearGradient', 'radialGradient', 'pattern', 'image', 'filter', 'foreignObject', 'text', 'use'].includes(t));
      versions.push({
        logicalKey: key, iconId: identity.id, dartId: identity.dartId, style,
        fileKey: evidence.fileKey, nodeId: row.id, rawName: row.name,
        setId: row.setId, setName: row.setName, width: row.width, height: row.height,
        viewBox: row.svg.match(/viewBox="([^"]+)"/)?.[1] ?? null,
        variantProperties: row.variantProperties, componentPropertyDefinitionsRef: row.setId,
        description: row.description, documentationLinks: row.documentationLinks,
        originalColors: colors, features, monochrome: !complex && colors.length === 1,
        file, assetPath: `assets/icons/system/${style}/${identity.id}.svg`,
        sha256: hash(row.svg), extractionStatus: 'exported',
        renderStatus: 'renderer-validated', issue: null, derived: false,
        sourceSnapshot: dir,
      });
    }
    const concept = {
      key, id: identity.id, dartId: identity.dartId, rawName: identity.rawName,
      aliases: [identity.id], mirrorInRtl: identity.mirrorInRtl,
      styles: ['fill', 'outline'], missingStyles: [],
    };
    concepts.push(concept);
    const ownVersions = versions.filter(v => v.logicalKey === key);
    output(`${dir}/icons.json`, json({ concepts: [concept], versions: ownVersions }), check);
    output(`${dir}/manifest.json`, json({
      schemaVersion: 'scoped-icon-pair-1.0', date: evidence.date,
      fileKey: evidence.fileKey, sourceAccess: evidence.sourceAccess,
      scope: evidence.scope, logicalIcons: 1, artworkVersions: 2,
      designerApproval: null, license: null, attribution: null,
      evidenceSha256: hash(fs.readFileSync(path.join(root, dir, 'evidence/pair.json'))),
      provenance: 'Original SVG_STRING bytes; never reconstructed or recolored in assets.',
    }), check);
  }
  return { concepts, versions };
}
module.exports = { supplements };
