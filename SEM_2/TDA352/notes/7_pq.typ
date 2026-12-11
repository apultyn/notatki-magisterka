= Post-quantum (PQ)

== PQ Cryptography

- when quantum computers are built, all RSA-based algorithms will be useless
- *Harvest now, decrypt later* approach - encrypted data can be stolen and saved today, wait for quantum computers and decrypt them
- *Mosca's Inequality* - how long your data stay "secure" for?
  - if your data must be secure until before Q-day - not necessary to migrate
  - $y$ - number of years needed for migration to PQ
  - $x$ - number of years the data must remain secret after that
  - $Q$ - number of years until quantum computer can break the current cryptography (Q-day)
- *Shor's algorithm*
  - solves factoring and discrete logarithms
  - exponential speedup: $O(log^3 N)$ quantum gates
  - affects nearly everything: RSA, DH, EIGamal
  - complitely breaks those algorithms
  - to fix it we have to migrate to PQ schemes
- *Grover's algorithm*
  - solves unstrictured search over $N$ items
  - quadratic speedup - $O(sqrt(N))$ steps
  - affects symmetric keys (AES)
  - weakens the strength of the keys
  - we have to double the key and output sizes
- classical vs PQ cryptography
  - classical honest party and adversary - classical cryptography is fine (RSA, DH, AES...)
  - classical honest party and quantum adversary - we need PQ cryptography
  - quantum honest party and adversary - quantrum cryptography, running on quantum hardware, e.g quantum key distribution

== Migration to PQ

- we need to migrate yesterday xD
- we need Key Exchange Mechanisms (KEM) and signatures methodes

== PQ based on hashes

- hash-based signatures - pre-image resistance
  - *Definition*
    - basically it should be infeasable for adversary to having an input and a hash, to find another input value that gives the same hash

=== Lamport Signature

- it is one-time use only
- *Definition*:
  - $H:X arrow.r Y$ - pre-image resistant hash function
  - $m in {0, 1}^v$ - messages ($v > 0$)
  - $"KeyGen"(1^n) arrow.r ("pk", "sk")$
    - sample $2 v$ random values $x_(i, b) limits(arrow.l.long)^\$ X$, one for each $i in {1, dots.c, v}$ and $b in {0, 1}$
    - compute $y_(i, b) = H(x_(i, b))$ for all $i$
    - set:
      $
        "sk" = mat(
          x_(1,0), x_(2,0), dots.c, x_(v,0);
          x_(1,1), x_(2,1), dots.c, x_(v,1)
        )
        quad
        "pk" = mat(
          y_(1,0), y_(2,0), dots.c, y_(v,0);
          y_(1,1), y_(2,1), dots.c, y_(v,1)
        )
      $
  - $"Sign"("sk", m) arrow.r sigma$
    - signature is a vector of pre-images of $H$ selected by bits of $m$ - for each position $i$ the bit $m[i]$ chooses the row of column $i$ of $"sk"$:
      $
        sigma = (x_(1, m[1]), x_(2, m[2]), dots.c, x_(v, m[v]))
      $
  - $"Verify"("pk", m, sigma) arrow.r {0, 1}$
    - accepted only if $H(sigma_i) = y_(i, m[i])$

#image("/assets/image-15.png")

- it works because quantum computing only weakens pre-image resistance and collision resistance, not complitely break it (Grover's algorithm), so given we have long enough output, it's still fine
- if key is reused for different message, whole preimage for differing bits is known, so it's not secure anymore

== Merkle signatures

- idea - expanding the one-time signatures (such as Lamport's) into a many time signature scheme while keeping post-quantum security
- *Construction*
  - let $H$ - collision-resistant hash function and $h$ - height of the tree (maximum amount of signed messages equal to $2^h$, that's how many leaves we have)
  - *key generation*
    + generate OTS keys - for every $i in {0, dots.c, 2^h - 1}$, generate Lamport keys $("pk"_i, "sk", i)$ and calculate leaf value for each by hashing pubilc key: $h_i = H("pk"_i)$
    + build Merkle tree - concat left and right child and hash it to get parent
    + public key is the root value of the tree. Secret key consists of all OTS key pairs together with the index of the next unused leaf
  - *signing*
    + select the next unused OTS key pair $("pk"_j, "sk"_j)$, update the index of next unused leaf
    + calculate OTS signature (in this case use Lamport sign function): $sigma' = "OTS"."Sign"("sk"_j, m)$
    + compute the authentication path
    + output the Merkle signature: $sigma = (j, sigma', "pk"_j, "auth-path"_j)$
  - *verifying*
    + check the OTS signature $"OTS"."Verify"("pk"_j, m, sigma') = 1$ (again, Lamport). If it doesn't match, reject the signature
    + calculate leaf $h_j = H("pk"_j)$
    + climb the tree using given path
    + accept if your final calculation matches the root, which is the public key

== PQ based on lattices

- KEM vs Key Exchange
  - in key exchange both parties contribute equally to the key, interactive
  - in KEM only one side decides the key
- *lattice* - regular grid of points extending through many dimenshions (krata in Polish)
  - example for 2 dimenshions:
    $
      L = {a v_1 + b v_2 : a, b in bb(Z)}
    $
  - or in matrix form:
    $
      A = (v_1 | v_2) = mat(a_(11), a_(12); a_(21), a_(22)k)
    $
  - for large matrixes (e.g $n = 768$), there is no efficient way of finding the lattice point closest to a given point (even quantum)
  - LWE problem - _Learning With Errors_
  - adding noise to the membership algorithm (you are close to lattice's node but not directly in it):
    $
      b = A dot.c s + epsilon mod q
    $
    - $A$ - uniform, known matrix
    - $s$ - secret
    - $e$ - random noise
  - example: #image("/assets/image-19.png")
  - without noise, adversary could just use Gaussian elimination or find the inverse of matrix $A$
