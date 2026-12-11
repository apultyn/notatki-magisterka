= Public Key Encryption (PKE)

- *Definition* - Public-Key Encryption (PKE) is a triple of PPT algorithms ($"KeyGen", E, D$) defined as:
  - $"KeyGen"(1^n) arrow.r ("pk", "sk")$ - probabilistic key generation algorithm that takes security parameter and outputs a public and secret key
  - $E("pk", m) arrow.r c$ - possibly randomised encryption algorithm that takes public key and message and outputs a ciphertext
  - $D("sk", m) arrow.r m'$ - determinisctic decryption algorithm
- $"KeyGen"$ and (ofter) $E$ are randomised
  - crutial for key generation, optional (but improving security) on encryption
- *Correctness*:
  $
    Pr[D("sk", E("pk", m)) = m] = 1
  $
- intended use is to generate a pair of keys and publish the public one, any sender can encrypt his message using it, and only proper receiver should be able to decrypt it

== Impossibility of prefectly secret PKE

- we assume a scheme of $("KeyGen", E, D)$ with message space $cal(M)$, $|cal(M)| gt.eq 2$ that satisfies correctness for all key pairs
- scheme can't satisfy the secrecy:
  $
    Pr[c arrow.l E("pk", m_0)] eq.not Pr[c arrow.l E("pk", m_1)]
  $
- proof by contradiction:
  - we have two distinct messages $m_0$ and $m_1$ ($m_0 eq.not m_1$)
  - we run the encryption algorithm on $m_0$ and get a $c$ (random output): $Pr[c arrow.l E("pk", m_0)] > 0$
  - by perfect secrecy:
    $
      Pr[c arrow.l E("pk", m_0)] = Pr[c arrow.l E("pk", m_1)] > 0
    $
  - using same public key, two distinct messages may produce the same ciphertext
  - that implies both:
    - $D("sk", c) = m_0$
    - $D("sk", c) = m_1$
  - which implies $m_0 = m_1$, which contradicts the assumption

== EIGamal encryption

- *Definition*:
  - $p$ - large prime
  - $g in bb(Z)_p^*$ - generator for a cyclic subgroup of prime order $q$
  - defined again with three functions:
    - $"KeyGen"(1^n) arrow.r ("pk", "sk")$
      - sample a secret exponent $x limits(arrow.l.long)^\$ bb(Z)_q$
      - compute public group element $h = g^x mod p$
      - output public key $"pk" = h$ and the secret key $"sk" = x$
    - $E("pk", m) arrow.r c$
      - given public key $"pk" = h = g^x$ and message $m$
      - sample ephemeral (ulotny) exponent $r limits(arrow.l.long)^\$ bb(Z)_q$
      - output a ciphertext $c = [c_1 = g^r mod p, c_2 = m dot.c h^r mod p]$
    - $D("sk", c)$
      - $c = (c_1, c_2)$
      - compute the shared key:
        $
          K = c_1^x mod p = (g^r)^x mod p = g^(r x) mod p
        $
      - recover the plaintext:
        $
          m = c_2 dot.c K^(-1) mod p = m dot.c h^r dot.c g^(- r x) mod p = m dot.c (g^x)^r dot.c g^(- r x) mod p = m
        $
- for algorithm to work, it needs to have large enough $q$ (usually $q > 2^1024$)
- *Correctness* - I just put it in the decryption
- *IND-CPA Security*
  - reminder - _INDistinguishable under Chosen Plaintext Attack_, you can get many ciphers as you want, then you give two messages and you have to guess which one was encrypted
  - proof by reduction - we assume that attack is not IND-CPA secure, then we prove that it break the DDH assuption: #image("/assets/image-11.png")
  - adversary A can win IND-CPA with non-neglegible advantage
  - DDH challenger provides $(g, g^x, g^y, T)$
    - adversary B doesn't know $x$, $y$ or if $T = g^(x y)$
  - adversary B sets $h = g^x$ and sends the public key to adversary A
  - adversary A sends two messages for IND-CPA game
  - B choses $b$ and constructs $c^* = (g^y, m_beta dot.c T)$ and sends to A
  - A guesses $b'$
  - if $T = g^(x y)$ then:
    $
      c^* = (g^y, m_beta dot.c g^(x y)) = (g^y, m_beta dot.c h^y) = E(h, m_beta)
    $
    - $y$ becomes ephemeral exponent
    - regular EIGamal encryption with $h = g^x$ as public key
    - as previously statet, adversary can guess with non-neglegible advantage, so:
    $
      Pr[b' = b | T = g^(x y)] = 1/2 + epsilon
    $
  - if $T = g^z$ then:
    - $c^* = (g^y, m_beta dot.c g^z)$
    - since $g^z$ is random element from group, multiplying it with constant member of group $m_beta$ gives another random element
    - ciphertext gives no information about $b$, so the probability of A guessing is:
      $
        Pr[b' = b | T = g^z] = 1/2
      $
  - finally, probability of B winning in DDH is equal to:
    $
      Pr[B "wins DDH"] = 1/2 Pr[b' = b | T = g^(x y)] + 1/2 Pr[b' eq.not b | T = g^z] = 1/4 + 1/4 + epsilon/2 = \ = 1/2 + epsilon/2
    $
- *Not IND-CCA secure*
  - adversary sends $m_0 = g$ and $m_1 = g^2$
  - challenger sends back the ciphertext:
    $
      c = (A, c') = (g^r, m_beta dot.c h^r) = (g^r, m_beta dot.c g^(r x)
    $
  - adversary asks to decrypt $z$ (he can, because $z eq.not c$):
    $
      z = (A, c' dot.c g) = (g^r, m_beta dot.c g^(r x) dot.c g)
    $
  - challenger decrypts the cipher:
    $
      x = D(A, z) = c_2 dot.c K^(-1) = frac(m_beta dot.c g^(r x) dot.c g, g^(r x)) = m_beta dot.c g
    $
  - adversary can divide by $g$ since it's known and gets the message

== IND-CCA

- _Indistinguishability under Chosen Ciphertext Attack_
#image("/assets/image-12.png")
- adversary interacts with dectryption oracle - he can send any ciphertext and he get's the message
- adversary sends two messages $m_0$ and $m_1$
- challenger randomizes bit $b$ and encrypts one of the message $m_b$, creating a challenge $dash(c)$
- from this point adversary can't use the oracle and must guess which message was encrypted

== Malleability (homomorphic encryption)

- homomorphic encryption scheme - when ciphertexts can be algebraically manipulated so that the result decrypts to a corresponding transformation of the underlying plaintext
- more broadly - when you manipulate cipher and get predictible decryption output
- it is incompatible with IND-CPA, since adversary would be able to modify challenge's bits to learn more about it

== Textbook RSA

- *Definition* - again 3 functions with $n$ - security parameter:
  - $"KeyGen"(1^n) arrow.r ("pk", "sk")$:
    - sample two $n$-bit prime numbers $p$ and $q$, set $N = p q$
    - pick random invertible element $e in bb(Z)_phi(N)^*$
    - convert modular inverse $d in bb(Z)_phi(N)^*$ of $e mod phi(N)$ ($d dot.c e = 1 mod phi(N)$)
    - output public key $"pk" = (N, e)$ and the secret key $"sk" = d$
  - $E("pk", m)$:
    - having $"pk" = (N, e)$ and message $m in bb(Z)_phi(N)^*$
    - compute ciphertext $c = m^e mod N$
  - $D("sk", c)$
    - having $"sk" = d$
    - recover plaintext $m = c^d mod N$
- it's *deterministic*
- *correctness*:
  - encryption: $c = m^e$
  - decryption: $m' = c^d$
  - need to prove that $m = m'$:
    $
      m' = c^d = m^(d e) = m^(1 + k phi(N)) = m dot.c m^(k phi(N)) = m dot.c (m^phi(N))^k = m mod N
    $
  - since $e d = 1 mod phi(N)$, there must exist integer $k$ such that $e d = 1 + k phi(N)$
  - $m^phi(N) = 1 mod N$ from Euler's theorem
- *textbook RSA is not IND-CPA secure*
  - adversary chooses 2 messages and sends them
  - it receives a ciphertext of one of them
  - since public key is known and algorithm is deterministic, adversary can just calculate ciphertexts of both messages himself xD
- *textbook RSA is not IND-CCA secure*
  - basically if it's not IND-CPA secure, it's not IND-CCA secure
  - but to prove it, after receiving the challenge $dash(c)$, adversary asks to decrypt:
    $c' = 2^e dash(c) mod N = 2^e m_beta^e mod N$ = $(2 m_beta)^e mod N$
  - challenger returns:
    $
      m' = c'^d mod N = ((2 m_beta)^e)^d mod N = 2 m_Beta mod N
    $
  - adversary can easily divide by 2 and get the chosen message

== RSA-OAEP

- _Optimal Asymmetric Encryption Padding_
- it guarantees IND-CCA security
- before encoding as in textbook version, message is encoded using optional public label $L$, random $"Seed"$ (fresh for every message), and a Mask Generation Function $"MGF"$
#image("/assets/image-13.png")

= Key Encapsulation Mechanisms (KEM)

- primitive that uses the receiver's public key to produce a fresh random key together with a ciphertext that encapsulates it
- part of hybrid encryption - using asymmetric encryption to share the symmetric key
- *Definition* - again three PPT algorithms:
  - $"KeyGen"(1^N) arrow.r ("pk", "sk")$ - probabilistic key generation algorithm outputting pair of keys
  - $"Encaps"("pk") arrow.r (c, k)$ - takes public key, outputs ciphertext $c$ and a key $k$
  - $"Decaps"("sk", c) = k$ - takes secret key and ciphertext, outputs secret key or failure
- sender *doesn't choose the key*, it's decided by encapsulation algorithm
- *correctness*:
  $
    Pr["Decaps"("sk", c) = k | "Encaps"("pk") = (c, k)] gt.eq 1 - "negl"(n)
  $

== EIGamal KEM

- *Definition* - let $p$ be a large prime, $g in bb(Z)_p^*$ be a generator for cyclic subgroup of prime order $q$ and $H$ be cryptographic hash function:
  - $"KeyGen"(1^n)$
    - sample $x limits(arrow.l.long)^\$ bb(Z)_p^*$
    - set $"pk" = h = g^x mod p$ and $"sk" = x$
  - $"Encaps"("pk")$
    - sample $r limits(arrow.l.long)^\$ bb(Z)_p^*$
    - compute $c = g^r mod p$ and $K = h^r$
    - output $(c, k = H(K))$
  - $"Decaps"("sk", c)$
    - compute $K = c^x mod p$
    - output $k = H(K)$

= Digital signatures

- *Definition* - again our triple:
  - $"KeyGen"(1^N) arrow.r ("pk", "sk")$
  - $"Sign"("sk", m) arrow.r sigma$ - returning signature $sigma$
  - $"Verify"("pk", m, sigma) in {0, 1}$ - deterministic verification algorithm
- *correctness*:
  $ "Verify"("pk", m, "Sign"("sk", m)) = 1 $

== Security game for signatures

- variants of adversary's powers:
  - *key-only* - he knows only the signers public key $"pk"$
  - *known signature attack* - he knows $"pk"$ and observers legitimate signatures (but can't choose the signed message)
  - *chosen message attack* - he can request signatures on messages of his choice
- variants of goals (increasingly stronger):
  - *existential forgery* - adversary produces a valid signature for message not previously signed
  - *strong forgery* - adversary produces a valid signature on chosen message, and this signature is different from all previously seen (including creating new signature for previously signed messages)
  - *universal forgery* - adversary generates valid signatures for any message of his choice without knowing private key
  - *total break* - adversary recovers the secret key

== EUF-CMA security game

- _Existential Unforgeability under Chosen Message Attack_
- strongest adversary capabilities with minimal damage accepted
#image("/assets/image-14.png")
- algorithm:
  + challenger $C$ generates key pair and sends public key to adversary
  + adversary $A$ can query the signing oracle on polynomial many messages $m_i$ and receives corresponding signatures $sigma_i$
  + $A$ eventually sends it's attempt of forgery $(m^*, sigma^*)$
    - obviously $m^*$ can't be queried before
  + $A$ wins if $"Verify"("pk", m^*, sigma^*)$

== RSA Signature scheme

- based on textbook RSA
- *Definition*:
  - $"KeyGen"(1^n) arrow.r ("pk", "sk")$:
    - sample two $n$-bit prime numbers $p$ and $q$, set $N = p q$
    - pick random invertible element $e in bb(Z)_phi(N)^*$
    - convert modular inverse $d in bb(Z)_phi(N)^*$ of $e mod phi(N)$ ($d dot.c e = 1 mod phi(N)$)
    - output public key $"pk" = (N, e)$ and the secret key $"sk" = d$
  - $"Sign"("sk", m) arrow.r sigma$
    - deterministic signing
    - $sigma = m^d mod N$
  - $"Verify"("pk", m, sigma) in {0, 1}$
    - accepted only if $m = sigma^e mod N$
- *not EUF-CMA secure*
  - choose 2 messages and request their signing: $sigma_1 = m_1^d mod N$ and $sigma_2 = m_2^d mod N$
  - calculate the forgery message as $m^* = m_1 dot.c m_2$ and the signature as $sigma^* = sigma_1 dot.c sigma_2 = (m_1 dot.c m_2)^d mod N$
    - $m^* eq.not m_1 and m^* eq.not m_2$
  - challenger verifies the signature as $m' = (sigma^*)^e = ((m_1 dot.c m_2)^d)^e mod N = m_1 dot.c m_2 = m^*$
  - verification is successfull

== Generic way to build EUF-CMA secure signatures

=== Trapdoor permutations

- *Definition*
  - $"KeyGen"(1^n) arrow.r ("sk", "pk")$ - generates public key and secret trapdoor
  - _forward_ algoritm $F("pk", dot.c): X arrow.r X$ - bijection that can be efficiently computed for anyone having public key
  - _inverse_ algorithm $I("sk", dot.c): X arrow.r X$ - efficiently computes $F("pk", y)^-1$ for any $y$ but only if you have a trapdoor $"sk"$

=== Hash and Sign

- since trapdoor permutations operate on fixed-sized inputs, hashing a message is useful
- *Full Domain Hash (FDH) Signing Recipe*
  - given a trapdoor one-way permutation $("KeyGen"_"trapdoor", F, I)$ over $X$ and a cryptographic hash function $H : {0, 1}^* arrow.r X$
  - $"KeyGen"_"signature"(1^n) = "KeyGen"_"trapdoor"(1^n) arrow.r ("pk", "sk")$ - key generation algorithms are the same
  - $"Sign"("sk", m)$ - compute $sigma = I("sk", H(m))$
  - $"Verify"("pk", m, sigma)$ - if $F("pk", sigma) = H(m)$, return 1


= Elliptic curves

- finite fields $(bb(Z)_p, +, x)$
- addition and multiplication
- elliptic curve: $ y^2 = x^3 + a x + b $
- the set of 7 solutions form a group: $ E(bb(F)_p) = {(x, y): y^2 = a x + b mod p} union {infinity} $
- $P, Q in E(bb(F)_p)$

== ECDSA

- digital signature using elliptic curves
- shorter keys and better security than RSA
- $"KeyGen"(1^n)$:
  - sample $d limits(arrow.l.long)^\$ [0, dots, n - 1]$
  - $"sk" = d$
  - $"pk" = Q = d star G$
- $"Sign"("sk", m)$:
  - sample $k limits(arrow.l.long)^\$ [0, dots, n - 1]$
  - $R = k star G$ - where $R$ is a random point on the elliptic curve since it's computed as generator $G$ multiplied by random number $k$
  - $r = R_x mod n$
  - $z = "sha256"(m)$
  - $s = "inv"(k) star (z + d star r) mod n$
  - $"sgn" = (r, s)$
- $"Verify"("pk", m, "sgn")$:
  - $z = "sha256"(m)$
  - $T = [z star "inv"(s) mod n] star G$
  - $P = ["inf"(s) star r mod n] star Q$
  - if $R = t + p$ return 1, otherwise 0