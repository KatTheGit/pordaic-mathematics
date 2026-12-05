# Pordaic Mathematics

A pordaic number, denoted $\mathbb{P}$, has an absolute (signless) value which can be any nonzero real number ($\in \mathbb{R}^+_*$), and has an assigned sign: positive ($+$), negative ($-$) or pleccative ( $|$ ).

- positives: $]0, +\infty]$
- negatives: $]0, -\infty]$
- pleccatives: $]0, |\infty]$

$0$ has no sign.

Signs have an arbitrary, cyclical order called "importance".
- $+$ more important  than $-$
- $-$ more important  than $|$
- $|$ more important  than $+$

### Notation

The symbol $\pm|$ (pronounced "plusminusplec") indicates any pordaic sign.

- $abs(x)$ is the absolute value of $x$.
- $sig(x)$ is the sign of $x$.

A pordaic number $x$ can be written: $sig(x) [abs(x)]$

## Operation 1: Pordition

Assigns 2 numbers to a result.

- If both numbers are of the same sign, then the result is an absolute addition of both, with the same sign.
- If the first number's sign is more important than the second, then the result is the absolute difference of both, with the sign of neither.
- If the first number's sign is less important than the second, then the result is the absolute addition of both, with the sign of neither.

If any of the numbers is zero, the non-zero number is maintained. Zero is the neutral element of pordition.

The result is called the **pordition** and is denoted $a$ # $b$ for two numbers $a, b \in \mathbb{P}$.

Pordition is:
- not commutative
- not associative

## Operation 2: Pordiplication

Assigns 2 numbers to a result.

The result is the absolute multiplication.
- If both numbers are of the same sign, the result is of the same sign.
- If they are of two different signs, the third sign is used.
- If either number is $0$, the result is $0$.

The result is called the **pordiplication** and is denoted $a \cdot b$ for two numbers $a, b \in \mathbb{P}$.

Pordiplication has no intrinsically neutral element. However, elements of each sign have two **translation elements**: $\pm| 1$ for each sign that isn't the element's own sign.

Pordiplication is:
- commutative
- not associative
- distributive with pordition with certain signs (formal proof needed).

## Notes

The reason there isn't there a simple substraction operation for two numbers of the same sign is because substraction implies addition of an opposite which implies numbers smaller than 0, which is not possible within-sign. Reducing the size of a pordaic number requires a pordition with another sign and a multiplication by a translation element of that sign.

Commutativity and associativity are not important as they highly rely on the original definitions of real arithmetics which are not at all compatible with the way the 3-sign system was defined. In consequence pordaic numbers should not be thought of similarly to real numbers, although they contain one.