# GitHub README Screenshot Guide

This guide explains how to add screenshots to `assignment2/assignment2_README.md` so that they render correctly on GitHub.

## Repository structure

Keep screenshots inside the repository, next to the README:

```text
assignment2/
├── assignment2_README.md
└── screenshots/
    ├── Screenshot-1.png
    ├── Screenshot-2.png
    └── Screenshot-3.png
```

Because the README is inside `assignment2/`, image paths must be relative to that directory:

```text
screenshots/Screenshot-1.png
```

Do not use a local computer path such as:

```text
/home/username/Downloads/Screenshot-1.png
```

A local path works only on your own computer and cannot be resolved by GitHub.

## Recommended filenames

Use simple filenames without spaces, special characters, or changing capitalization:

```text
Screenshot-1.png
Screenshot-2.png
Screenshot-16A.png
```

Avoid filenames like:

```text
Screenshot 1.png
Screenshot (final).png
```

If screenshots already have spaces, rename them before committing:

```bash
cd ~/devops/ansible/Ansible_35/assignment2/screenshots

for file in *; do
  new_name=$(printf '%s' "$file" | sed 's/ /-/g')
  [ "$file" = "$new_name" ] || mv -- "$file" "$new_name"
done
```

## Markdown image syntax

A plain path is only displayed as text:

```text
screenshots/Screenshot-1.png
```

Use Markdown image syntax to render the image:

```markdown
![Screenshot 1](screenshots/Screenshot-1.png)
```

The format is:

```markdown
![alternative text](relative-image-path)
```

For this repository, examples are:

```markdown
![Screenshot 1](screenshots/Screenshot-1.png)
![Screenshot 2](screenshots/Screenshot-2.png)
![Screenshot 16A](screenshots/Screenshot-16A.png)
```

## Add a new screenshot

From the repository root:

```bash
cd ~/devops/ansible/Ansible_35
```

Copy the new screenshot into the repository folder:

```bash
cp ~/Downloads/Screenshot-22.png assignment2/screenshots/
```

Confirm that the file exists:

```bash
ls -lh assignment2/screenshots/Screenshot-22.png
```

Open the assignment README:

```bash
nano assignment2/assignment2_README.md
```

Add the image reference at the required location:

```markdown
### Screenshot 22

![Screenshot 22](screenshots/Screenshot-22.png)
```

Save the file with `Ctrl+O`, press `Enter`, and exit with `Ctrl+X` when using Nano.

## Verify before pushing

Check that the image reference exists in the README:

```bash
grep -F -n 'Screenshot-22' assignment2/assignment2_README.md
```

Check that the image file exists:

```bash
test -f assignment2/screenshots/Screenshot-22.png && echo "image exists"
```

Check for accidental local paths:

```bash
grep -nE '/home/|Downloads|PLACEHOLDER' assignment2/assignment2_README.md
```

This command should produce no output.

Check Git changes:

```bash
git status
```

## Commit and push

Only add the intended README and screenshot files:

```bash
git add assignment2/assignment2_README.md assignment2/screenshots/Screenshot-22.png
git commit -m "Add screenshot 22 to assignment 2 README"
git push origin Happyrana567
```

For multiple new screenshots:

```bash
git add assignment2/assignment2_README.md assignment2/screenshots/
git commit -m "Add assignment 2 screenshots"
git push origin Happyrana567
```

Do not add local inventory backups or private keys:

```text
hosts.backup
devopsninja-key.pem
```

## Troubleshooting

### Image path appears as text

The Markdown wrapper is missing. Change:

```text
screenshots/Screenshot-1.png
```

to:

```markdown
![Screenshot 1](screenshots/Screenshot-1.png)
```

### Image shows as broken

Check these items:

- The path starts with `screenshots/` because the README is inside `assignment2/`.
- The filename and extension exactly match the file in `assignment2/screenshots/`.
- Linux and GitHub paths are case-sensitive.
- The screenshot was added and committed.
- The commit was pushed to the branch being viewed on GitHub.
- There are no spaces or accidental characters in the filename.

Useful comparison commands:

```bash
find assignment2/screenshots -maxdepth 1 -type f -printf '%f\n' | sort -V
grep -F 'screenshots/' assignment2/assignment2_README.md
```

### Bash error: `event not found`

Bash may treat `!` as history expansion. Use single quotes with `grep -F`:

```bash
grep -F -n '![Screenshot' assignment2/assignment2_README.md
```

Do not use double quotes around a pattern containing `!` in an interactive Bash shell.

## Final checklist

- [ ] Screenshot is inside `assignment2/screenshots/`.
- [ ] Filename uses simple characters and no spaces.
- [ ] README uses `![alt text](screenshots/filename.png)`.
- [ ] Image path is relative, not a local `/home/...` path.
- [ ] Filename and extension match exactly.
- [ ] `git status` was checked.
- [ ] README and image were committed.
- [ ] Changes were pushed to `Happyrana567`.
- [ ] GitHub README preview shows the image.
