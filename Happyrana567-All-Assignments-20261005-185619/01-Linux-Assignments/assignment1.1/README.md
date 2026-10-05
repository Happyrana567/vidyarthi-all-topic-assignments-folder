## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Linux Assignment 01

## Objective
This assignment covers basic Linux file and directory operations using terminal commands only.

---

## Step 1: Check the Current Working Directory

```bash
pwd
```

---

## Step 2: Create a Directory Named `linux`

```bash
mkdir linux
```

---

## Step 3: Create `Assignment-01` Inside the `linux` Directory

```bash
mkdir linux/Assignment-01
```

---

## Step 4: Create `dir1` Inside `/tmp`

```bash
mkdir /tmp/dir1
```

---

## Step 5: Create the Following Directory Structure Using a Single Command

```
/tmp
└── dir1
    └── dir2
        └── dir3
```

```bash
mkdir -p /tmp/dir1/dir2/dir3
```

---

## Step 6: Delete the `dir3` Directory

```bash
rmdir /tmp/dir1/dir2/dir3
```

---

## Step 7: Create an Empty File Named After Your First Name

```bash
touch /tmp/Happy
```

---

## Step 8: Add the First Line Without Using an Editor

```bash
echo "This is my first line" > /tmp/Happy
```

---

## Step 9: Append Another Line Without Overwriting the Existing Content

```bash
echo "this is a additional content" >> /tmp/Happy
```

---

## Step 10: Create a File Named After Your Last Name with Initial Content

```bash
echo "Rana is my last name" > /tmp/Rana
```

---

## Step 11: Insert a Line at the Beginning of the File (Without Using `sed`)

```bash
(echo "this is line at the beginning"; cat /tmp/Rana) > /tmp/temp
mv /tmp/temp /tmp/Rana
```

---

## Step 12: Append Additional Lines to the File

```bash
echo "Line 2" >> /tmp/Rana
echo "Line 3" >> /tmp/Rana
echo "Line 4" >> /tmp/Rana
echo "Line 5" >> /tmp/Rana
echo "Line 6" >> /tmp/Rana
echo "Line 7" >> /tmp/Rana
echo "Line 8" >> /tmp/Rana
echo "Line 9" >> /tmp/Rana
echo "Line 10" >> /tmp/Rana
```

---

## Step 13: Display the Top 5 Lines of the File

```bash
head -5 /tmp/Rana
```

---

## Step 14: Display the Bottom 2 Lines of the File

```bash
tail -2 /tmp/Rana
```

---

## Step 15: Display Only the 6th Line of the File

```bash
head -6 /tmp/Rana | tail -1
```

---

## Step 16: Display Lines 3 to 8 of the File

```bash
head -8 /tmp/Rana | tail -6
```

---

## Step 17: List All Contents of `/tmp` (Including Hidden Files)

```bash
ls -la /tmp
```

---

## Step 18: List Only Files Inside `/tmp`

```bash
find /tmp -maxdepth 1 -type f
```

---

## Step 19: List Only Directories Inside `/tmp`

```bash
find /tmp -maxdepth 1 -type d
```

---

## Step 20: Copy the `Rana` File to `/tmp/dir1/dir2`

```bash
cp /tmp/Rana /tmp/dir1/dir2/
```

---

## Step 21: Copy the File Again with a Different Name

```bash
cp /tmp/Rana /tmp/dir1/dir2/Rana.copy
```

---

## Step 22: Rename the First Name File

```bash
mv /tmp/Happy /tmp/Happy_New
```

---

## Step 23: Move the `Rana` File to `/tmp/dir1`

```bash
mv /tmp/Rana /tmp/dir1/
```

---

## Step 24: Clear the Contents of `Rana.copy`

```bash
> /tmp/dir1/dir2/Rana.copy
```

---

## Step 25: Delete `Rana.copy`

```bash
rm /tmp/dir1/dir2/Rana.copy
```

---

## Step 26: Verify the Final Directory Structure

```bash
find /tmp/dir1
```

or

```bash
tree /tmp/dir1
```

---

## Outcome

After completing this assignment, you will have practiced:

- Working with directories (`mkdir`, `rmdir`)
- Creating files (`touch`)
- Writing and appending file contents (`echo`)
- Viewing file contents (`head`, `tail`)
- Listing files and directories (`ls`, `find`)
- Copying files (`cp`)
- Renaming and moving files (`mv`)
- Clearing file contents (`truncate` / redirection)
- Deleting files (`rm`)
