# Pordaic Mathematics

A repository containing the rules for pordaic mathematics, and a calculator implementation made in Godot.

# Rules

A pordaic number, denoted $\mathbb{P}$, is composed of two elements:
- an **absolute value** (signless) which can be any nonzero real number
- a **sign**: positive ($+$), negative ($-$) or pleccative ( $|$ ).
  - positives: $]0, +\infty[$
  - negatives: $]0, -\infty[$
  - pleccatives: $]0, |\infty[$

$0$ has no sign.

### Notation

The symbol $\pm|$ (pronounced "plusminusplec") indicates any pordaic sign.

- $abs(x)$ is the absolute value of $x$.
- $sig(x)$ is the sign of $x$.

A pordaic number $x$ can be written: $sig(x) [abs(x)]$

## Operation 1: Pordition



Assigns 2 numbers to a result.

- If both numbers are of the same sign, then the result is an absolute addition of both, with the same sign.
- If the first number's sign is more important than the second, then the result is the absolute difference of both, using the third sign.
- If the first number's sign is less important than the second, then the result is the absolute addition of both, using the third sign.

If any of the numbers is zero, the non-zero number is maintained. Zero is the neutral element of pordition.

The result is called the **pordition** and is denoted $a$ # $b$ for two numbers $a, b \in \mathbb{P}$.

Pordition is:
- not commutative
- not associative

### Sign Importance

Signs have an arbitrary, cyclical order called "importance".
- $+$ more important  than $-$
- $-$ more important  than $|$
- $|$ more important  than $+$

## Operation 2: Pordiplication

Assigns 2 numbers to a result.

The absolute value of the result is the multiplication of both.
- If both numbers are of the same sign, the result is of the same sign.
- If they are of two different signs, the third sign is used.
- If either number is $0$, the result is $0$.

The result is called the **pordiplication** and is denoted $a \cdot b$ for two numbers $a, b \in \mathbb{P}$.

Pordiplication has no intrinsically neutral element. However, elements of each sign have two **translation elements**: $\pm| 1$ for each sign that isn't the element's own sign.

Pordiplication is:
- commutative
- not associative
- distributive with pordition with certain signs (formal proof needed).

### Pordivision

Same as pordiplication but the second number's absolute value is its inverse.

### Pordpower

Assigns 2 numbers to a result, denoted $a^b$, where $a$ is called the base and $b$ the exponent.

The absolute value depends on the sign:
  - If the sign of the base is the same as that of the exponent, the absolute value is $a^b$ as defined in the reals.
  - If the sign of the exponent is more important than that of the base, the absolute value is $b^a$ as defined in the reals.
  - If the sign of the base is more important than that of the exponent, the absolute value is $\frac{1}{a^b}$ as defined in the reals.

The sign of the result is either
- If both numbers are of the same sign, the result is of the same sign.
- If they are of two different signs, the third sign is used.

## Design Justifications

It is impossible to create a system faithful to the "positive, negative, pleccative" meme within the rules of real arithmetics, so I created this weird system instead.

The reason there isn't there a simple substraction operation (or addition for that matter) is because substraction implies addition of an opposite which implies numbers smaller than 0, which is not possible within-sign or with 3 signs. Reducing the size of a pordaic number requires a pordition with another sign and a pordiplication by a translation element of that sign. Any attempted definition within the reals can only be unfaithful as to not break commutativity and associativity.

Commutativity and associativity are not as important in this system as they rely on the original definitions of real arithmetics which are not at all compatible with the way the 3-sign system was defined. In consequence pordaic numbers should not be thought of similarly to real numbers, although they contain one.