## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 3 - Shell Scripting

## Objective

This assignment consists of two shell scripting tasks:

* **Part A:** Generate different star patterns based on the size and pattern type provided by the user.
* **Part B:** Print `tom`, `cat`, or `tomcat` depending on the divisibility of the input number.

---

# Part A - drawStar.sh

## Description

`drawStar.sh` is a shell script that generates different star (`*`) patterns based on two command-line arguments:

1. **Size** – Number of rows.
2. **Type** – Pattern type (`t1` to `t7`).

The script validates the input arguments before generating the requested pattern.

---

## Usage

```bash
./drawStar.sh <size> <type>
```

### Example

```bash
./drawStar.sh 5 t3
```

---

## Supported Pattern Types

| Pattern | Description                       |
| ------- | --------------------------------- |
| t1      | Right-aligned increasing triangle |
| t2      | Left-aligned increasing triangle  |
| t3      | Centered pyramid                  |
| t4      | Left-aligned decreasing triangle  |
| t5      | Right-aligned decreasing triangle |
| t6      | Inverted pyramid                  |
| t7      | Diamond                           |

---

## Implementation Details

The script uses:

* Command-line arguments (`$1` and `$2`)
* Input validation
* `case` statement for pattern selection
* Helper functions for printing spaces and stars
* Nested `for` loops for pattern generation

### Helper Functions

* `print_spaces()` – Prints the required number of spaces.
* `print_stars()` – Prints the required number of stars.

These helper functions eliminate duplicate code and improve readability.

---

## Invalid Input Handling

The script displays a usage message if:

* Size is not provided.
* Pattern type is not provided.
* An unsupported pattern type is entered.

Example:

```bash
./drawStar.sh
```

Output:

```
Usage: ./drawStar.sh <size> <type t1-t7>
```

---

# Part B - printTomcat.sh

## Description

`printTomcat.sh` accepts one integer as input and prints output based on divisibility rules.

---

## Usage

```bash
./printTomcat.sh <number>
```

---

## Conditions

| Condition       | Output    |
| --------------- | --------- |
| Divisible by 3  | tom       |
| Divisible by 5  | cat       |
| Divisible by 15 | tomcat    |
| Otherwise       | No output |

---

## Examples

```bash
./printTomcat.sh 6
```

Output

```
tom
```

---

```bash
./printTomcat.sh 10
```

Output

```
cat
```

---

```bash
./printTomcat.sh 30
```

Output

```
tomcat
```

---

## Implementation Details

The script uses:

* Command-line argument (`$1`)
* Input validation
* Arithmetic expansion
* Modulus (`%`) operator
* `if`, `elif` conditional statements

The script checks divisibility by **15 first**, followed by **3** and **5**, ensuring correct output for numbers divisible by both 3 and 5.

---

# Concepts Covered

* Shell scripting
* Command-line arguments
* Functions
* Input validation
* Conditional statements
* Case statement
* Nested loops
* Arithmetic operations
* Modulus operator
* Pattern printing
* Reusable functions

---

# Files Included

```
drawStar.sh
printTomcat.sh
assignment_3_readme.md
```

---

# Conclusion

This assignment demonstrates the use of Bash scripting fundamentals including command-line arguments, functions, conditional statements, loops, reusable code, and arithmetic operations. The scripts are designed to be simple, modular, and easy to understand while meeting all assignment requirements.

