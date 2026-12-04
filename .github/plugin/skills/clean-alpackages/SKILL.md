---
name: clean-alpackages
description: >
  Clean Business Central AL symbol packages.
  Remove outdated .app versions from .alpackages folders,
  keeping only the latest version of each extension.
  Supports single-folder projects and multi-root VS Code workspaces.
---

# Clean AL Packages

## When to use

Use this skill when the user asks to:
- Clean .alpackages folders.
- Remove outdated AL symbol packages.
- Keep only the latest version of each Business Central extension.
- Clean symbols across a VS Code workspace.

## Instructions

1. Determine whether VS Code is using a single-folder project
   or a multi-root workspace.
2. Locate the relevant .alpackages folders.
3. Run the PowerShell script in simulation mode first.
4. Present the packages that would be deleted.
5. Ask for confirmation before deleting files.
6. Execute the cleanup script.
7. Report:
   - Deleted packages.
   - Retained packages.
   - Total number of deleted and retained files.

## Script

Use the PowerShell script located at:

scripts/Clean-ALPackages.ps1

For multi-root workspaces, provide the .code-workspace file path
using the -WorkspaceFile parameter.