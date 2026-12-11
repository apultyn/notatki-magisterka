= Secret sharing

== How to store a key

- two goals - have it readily available and keep it secure
- a bit of contradiction
- intuition - treasure map
  - splitting a key into parts
  - single part doesn't help much, only whole key
- formalizing the intuition:
  - *share*:
    $
      S(n, t, s) arrow.r {s_1, dots, s_n}
    $
    - outputing $n$ shares of $s$, with only $t$ needed to reconstruct
    - obviously $t < n$
  - *reconstruct*:
    $
      R(s_{i_1}, dots, s_{i_t}) arrow.r s
    $
    - given any subset of $t$ shares
    - deterministically recomputes the secret
- properties:
  - *$t$-correctness* - any set of $t<n$ can reconstruct $s$
  - *$(t-1)$-security* - any subset of less than $t$ parties can't compute $s$ (also good for those parties to not reveal any information about $s$)

=== Simple construction - $n$-out-of-$n$ additive

- $S(n, s)$:
  - sample random $s_1, dots, s_{n-1}$ from $Z_N$
  - compute $s_n = s - (s_1 + dots + s_{n-1}) mod{N}$ - subtract sum of all previous parts
- $R(s_1, dots, s_n)$:
  - just add up all the shares

=== Replicated secret sharing

- problem - every party holds $binom(n, t)$ elements, which is a lot

=== Shamir Secret Sharing Scheme

- few facts about polynomials:
  - $f(x) = a_d x^d + a_{d-1}^{d-1} + dots + a_1 x + a_0$ with $a_d eq.not 0$
  - given $d$ points, there are *many* polynomials of degree $d$ through them
    - many means infinite in real number space or finite in the whole number space
  - given $d+1$ points, there is only *one* polynomial of degree $d$ going through them
- intuition
  - $t$-out-of-$n$
  - construction of random polynomial $f$ of degree $t-1$ passing through the point $(0, s)$
  - compute the share for party $P_i$ as $s_i = f(i) mod{p}$ for $i in {1, 2, dots, n}$
  - shares $s_i$ look random, but if you collect enough shares there is only one polynomial that goes through all of them
- we use Lagrange interpolation:
  - big formula, but:
    - $cal(l)_i^I(x_i) = 1$
    - $cal(l)_i^I(x_j) = 0$ for $j eq.not i$
  - because we have enough points, $g = f$
- scheme:
  - $S(n, t, s)$:
    - pich a prime $p > n$ and $s in bb(Z)_p$
    - sample random ceofficients of the polynomial $a_1, dots, a_{t-1}$ from $bb(Z)_p$ and build the polynomial
  - $R(s_{i_1}, dots, s_{i_t})$
    - given $t$ shares, use Lagrange interpolation and output $s = f(0)$

== Verifiable secret sharing

- what if dealer is dishonest
- *Pedersen VSS*
  - chosse two random polynomials
  - basically use Pedersen commitment of pairs of coefficients of the polynomials
- again, this algorithm has loads of memory footprint

== Secret sharing

- problem with Shamir - share is as long as a secret, also message must be smaller than chosen prime
- we can try to give up unconditional security
- idea - encrypt the message and share the encryption key
- share:
  - encrypt a message under a random key
  - publish the ciphertext
  - share the key with shamir scheme
- reconstruct
  - reconstruct the key
  - decrypt the message

== Why Threshold cryptography?

- 