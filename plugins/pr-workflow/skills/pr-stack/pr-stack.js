#!/usr/bin/env node
// Prints open PRs as a dependency tree: a PR whose base is another PR's head branch nests under it.
// Usage: pr-stack [--all]   (default: only PRs authored by you, plus any PR they stack on)
const {execFileSync} = require('node:child_process');

const all = process.argv.includes('--all');
const prs = JSON.parse(
	execFileSync(
		'gh',
		['pr', 'list', '--state', 'open', '--limit', '200', '--json', 'number,title,headRefName,baseRefName,isDraft,reviewDecision,author,url'],
		{encoding: 'utf8'},
	),
);
const me = execFileSync('gh', ['api', 'user', '-q', '.login'], {encoding: 'utf8'}).trim();

const byHead = new Map(prs.map((pr) => [pr.headRefName, pr]));
const children = new Map();
for (const pr of prs) {
	const parentKey = byHead.has(pr.baseRefName) ? `#${byHead.get(pr.baseRefName).number}` : pr.baseRefName;
	children.set(parentKey, [...(children.get(parentKey) ?? []), pr]);
}

const mine = (pr) => pr.author.login === me || (children.get(`#${pr.number}`) ?? []).some(mine);
const status = (pr) => [pr.isDraft && 'draft', pr.reviewDecision?.toLowerCase().replace('_', ' ')].filter(Boolean).join(', ');

const print = (pr, depth) => {
	if (!all && !mine(pr)) return;
	const tag = status(pr);
	console.log(`${'   '.repeat(depth)}└─ #${pr.number} ${pr.title}${tag ? `  [${tag}]` : ''}  (${pr.headRefName})`);
	for (const child of children.get(`#${pr.number}`) ?? []) print(child, depth + 1);
};

const roots = [...children.keys()].filter((key) => !key.startsWith('#')).sort();
for (const base of roots) {
	const visible = children.get(base).filter((pr) => all || mine(pr));
	if (!visible.length) continue;
	console.log(base);
	for (const pr of visible) print(pr, 0);
}
