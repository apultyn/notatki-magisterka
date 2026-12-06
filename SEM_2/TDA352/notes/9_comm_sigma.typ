= Commitment schemes

== Main idea

- like a letter, we have a message that was commited to
- nobody can read the message and author can't change what he commited to
- *hiding* - message can't be read before opening the envelope
- *binding* - once the envelope is passed, sender can't change the message
- *Definition*:
  - two algorithms:
    - *Commit* - takes message, sample $r$ and send $c = "Com"(m, r)$
    - *Open* - send $(m, r)$, receiver accepts message only if $c = "Com"(m, r)$
  - commit uses random parameter from randomness space $cal(R)$
- security game for hiding:
  - same as IND-CPA, with $"Com"$ in place of $E$
  - commitment scheme is:
    - *computationally hiding* - if for every efficient adversary $cal(A), |Pr[cal(A) "wins"]  - 1/2| lt.eq "negl"(lambda)$
    - *perfectly hiding* - if $Pr[cal(A) "wins"] = 1/2$, unbounded
- security game for binding:
  - adversary sends two messages with two random parameters
  - adversary wins if messages are not equal while commitments are
  - with perfect binding, adversary can't win, even unbounded
- no scheme is both perfectly hiding and binding
  - when scheme is perfectly binding, each $c$ opens to exactly one $m$, and unbounded receiver can check all the message space and find $"Com"(m, r) = c$, so it's not hiding
  - when scheme is perfectly hiding, $c$ reveals nothing about $m$, so it opens to any other message $m'$

== Pedersen commitments

- *Definition*:
  - we have:
    - $bb(G) = chevron.l g chevron.r$ of prime order $q$
    - $h in bb(G)$ - another generator such as nobody knows $log_g h$
  - $forall m, r in bb(Z)_q quad "Com"(m, r) = g^m h^r$
- *Theorem - perfectly hiding*
  - find a commitment $c = g^m_beta h^r$ for some known $m_0, m_1$, random value $r$
  - we know $c star g^-m_beta = h^r$
  - since $h$ is a generator, then there are unique $c star g^-m_0 = h^r_0$ and $c star g^-m_1 = h^r_1$
  - $r_0, r_1$ are uniformly sampled (they are equally likely)
  - so adversary has nothing better than guessing
- *Binding - computationally binding*
  - assuming discrete logarithm problem is hard in $bb(G)$
- homomorphic - $"Com"(m_1; r_1) dot.c "Com"(m_2; r_2) = "Com"(m_1 + m_2; r_1 + r_2)$:
  - $
      "Com"(3;2) = "Com"(3;2) star "Com"(4;1) = 2^3 dot.c 3^2 dot.c 2^4 dot.c 3^1 mod 47 = 2^7 dot.c 3^4 = "Com"(7;4)
    $
  - malleable, but sometimes useful

== Hash-based commitments

- $
    "Com"(m, r) = H(m parallel r), quad r limits(arrow.l.long)^\$ {0, 1}^256
  $
- both hiding and binding are computational

= Sigma protocols

- interactive proof - proving things about secrets
- *Definition: Relation*:
  - relation $R$ is a set of pairs $(x, w)$
    - statement $x$ is public
    - witness $w$ is secret
  - $(x, w) in bb(R)$ can be checked efficiently
#table(
  columns: (auto, auto, auto, auto),
  table.header([*Algorithm*], [*Instance/statement*], [*Witness*], [$(x, w) in R space "if"$]),
  [Hash preimage], $y$, $m$, $H(m) = y$,
  [Discrete logarithm], $X$, $x$, $X = g^x$,
  [Equal discrete logarithms], $(X, Y)$, $x$, $X = g^x, space Y = h^x$,
  [Pedersen], $c$, $(m, r)$, $c = "Com"(m, r)$,
)
- *Definition: $Sigma$-protocol*
  - we have relation $R$
  - protocol between *prover* $P(x, w)$ and a *verifier* $V(x)$ in three rounds:
    + commitment $a$
    + challenge $e$
    + response $z$
  - they must satisfy:
    + completness - honset prover is accepted
    + special soundness - guarantees that prover knows the witness
    + special HZVK - verifier knows nothing about witness

== Schnorr's protocol

- proving knowledge of a discrete logarithm - "I know such $x$ that $X = g^x$"
- algorithm:
  - commit phase
    - get random expontent $r limits(arrow.l.long)^\$ Z_q$
    - calculate $a = g^r$ and send to verifier
  - challenge
    - verifier gets another random exponent $e limits(arrow.l.long)^\$ Z_q$
  - response
    - prover calculates $z = r + e dot.c x mod q$
    - verifier accepts if $g^z = a dot.c X^e$
- special soundess
  - there is an efficient algorithm $"Ext"$ (the *extractor*) that given two accepting transcripts $(a, e, z)$ and $(a, e', z')$ with the same $a$ and $e eq.not e'$, outputs a witness $w$ with $(x, w) in R$
