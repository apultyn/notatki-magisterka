= Zero knowledge

= Removing interaction

== Problem with interaction

- verifier must be online
- every verifier needs its own run
- proof can't be attached to an email, transaction or certificate

== Fiat-Shamir transform

- replacing the verifier's uniformly sampled challenge by a hash:
  $
    e = H(g, X, a)
  $
- 