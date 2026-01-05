#!/usr/bin/env node

const { readFileSync } = require("fs");
const { join } = require("path");

const packageJsonPath =
  process.argv[2] || join(__dirname, "..", "..", "..", "package.json");
const packageJson = JSON.parse(readFileSync(packageJsonPath, "utf-8"));
const version = packageJson.version || "1.0.0";
const timestamp = Date.now();
const buildId = `${version}-${timestamp}`;

console.log(buildId);

