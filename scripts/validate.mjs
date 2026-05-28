import { existsSync, readFileSync, readdirSync, statSync } from "node:fs";
import path from "node:path";

const root = process.cwd();
const requiredFiles = [
  "makepay.gemspec",
  "Gemfile",
  "Rakefile",
  "lib/makepay.rb",
  "lib/makepay/version.rb",
  "lib/makepay/client.rb",
  "lib/makepay/errors.rb",
  "lib/makepay/payment_link.rb",
  "lib/makepay/webhook.rb",
  "test/webhook_test.rb",
  "test/payment_link_test.rb",
  "README.md",
  "CHANGELOG.md",
  "LICENSE",
  "SECURITY.md",
  "CONTRIBUTING.md",
  "docs/ROADMAP.md",
  "docs/REPOSITORY_PROTECTION.md"
];

const forbiddenPatterns = [
  new RegExp("Jo" + "zef\\s+Voj" + "tas", "i"),
  new RegExp("orange" + "btc", "i"),
  new RegExp("vc" + "p_[A-Za-z0-9]+"),
  new RegExp("sb" + "p_[A-Za-z0-9]+"),
  new RegExp("Payments" + "2025", "i")
];

function fail(message) {
  console.error(`validate: ${message}`);
  process.exitCode = 1;
}

for (const file of requiredFiles) {
  if (!existsSync(path.join(root, file))) {
    fail(`missing ${file}`);
  }
}

const gemspec = readFileSync(path.join(root, "makepay.gemspec"), "utf8");
for (const expected of ["spec.name = \"makepay\"", "rubygems_mfa_required", "required_ruby_version"]) {
  if (!gemspec.includes(expected)) {
    fail(`gemspec missing ${expected}`);
  }
}

const webhook = readFileSync(path.join(root, "lib/makepay/webhook.rb"), "utf8");
for (const expected of ["OpenSSL::HMAC.hexdigest", "secure_compare", "bytesize"]) {
  if (!webhook.includes(expected)) {
    fail(`webhook helper missing ${expected}`);
  }
}

function listFiles(directory) {
  const files = [];
  for (const entry of readdirSync(directory)) {
    if ([".git", "pkg", "vendor", "node_modules"].includes(entry)) {
      continue;
    }
    const absolute = path.join(directory, entry);
    const relative = path.relative(root, absolute);
    const stat = statSync(absolute);
    if (stat.isDirectory()) {
      files.push(...listFiles(absolute));
    } else {
      files.push(relative);
    }
  }
  return files;
}

for (const file of listFiles(root)) {
  const body = readFileSync(path.join(root, file), "utf8");
  for (const pattern of forbiddenPatterns) {
    if (pattern.test(body)) {
      fail(`${file} contains forbidden pattern ${pattern}`);
    }
  }
}

if (process.exitCode) {
  process.exit();
}

console.log("validate: Ruby gem metadata and safety checks passed");
