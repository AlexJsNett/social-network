import { readFileSync } from "fs";
import { join, dirname } from "path";
import { execSync } from "child_process";
import { fileURLToPath } from "url";

const getVersion = (packageJsonPath?: string): string => {
  try {
    const path = packageJsonPath || join(process.cwd(), "package.json");
    const packageJson = JSON.parse(readFileSync(path, "utf-8"));
    return packageJson.version || "1.0.0";
  } catch {
    return "1.0.0";
  }
};
// Web generateBuildId

export const generateBuildId = async (
  packageJsonPath?: string
): Promise<string> => {
  if (process.env.NEXT_PUBLIC_BUILD_ID || process.env.BUILD_VERSION) {
    return process.env.NEXT_PUBLIC_BUILD_ID || process.env.BUILD_VERSION || "";
  }
  const timestamp = Date.now();
  const version = getVersion(packageJsonPath);
  return `${version}-${timestamp}`;
};

// API  getBuildVersion,

export const getBuildVersion = (packageJsonPath?: string): string => {
  try {
    const path = packageJsonPath || join(process.cwd(), "package.json");
    // Get the directory of the current file in ESM
    const currentDir = dirname(fileURLToPath(import.meta.url));
    const scriptPath = join(
      currentDir,
      "..",
      "..",
      "scripts",
      "get-build-id.cjs"
    );
    return execSync(`node "${scriptPath}" "${path}"`, {
      encoding: "utf-8",
      cwd: process.cwd(),
    }).trim();
  } catch {
    const timestamp = Date.now();
    const version = getVersion(packageJsonPath);
    return `${version}-${timestamp}`;
  }
};
