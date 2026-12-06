= Signal Protocol

== Motivation

- desirable properties for Instant Messaging (IM) apps:
  + _Confidentiality_ - no one besides the communicating parties should be able to read messages
  + _Message integrity_ - no one should be able to modify the message
  + _Authenticaton_ - sender and receiver should be guaranteed that they are communicating with each other
  + _Forward secrecy_ - if at time $t^*$ conversation is compromised, *prior* messages should remain secret
  + _Backward secrecy_ - if at time $t^*$ conversation is compromised,there exists a time $t' > t^*$ such that messages sent after t' regain secrecy
- *healing window* - period of vulnerability between new fresh key exchange

== Diffie-Hellman Key Exchange (DH)

- previously introduced

== Key Derivation Function (KDF)

- deterministic algorithm that takes a previously generated key and more inputs and outputs one or more fresh keys
- properties:
  - _Resilience_ - output key appears to be random for adversary
  - _Forward security_ - output keys from the past appear to be random to adversary who learns the KDF key at some point in time
  - _Break-in security_ - future keys appear random to adversaries who learns the KDF key at some point in time, provided that future inputs have added sufficient entropy

== Authenticated Encryption with Associated Data (AEAD)

- authenticated encruption scheme
- allows additional non-encrypted data data to be included in the message, that can be also authenticated
- given plaintext $m$ and associated data $"AD"$, outputs a ciphertext $c$, unmodified copy od $"AD"$ and an authentication tag $t$ for the first two

== Extended Triple Diffie-Hellman Key Agreement Protocol (X3DH)

- in IM setting, both parties should be able to send messages and authenticate each other even if one of them is offline
- X3DH is used during chat initialization phase of signal protocol
- 3 parties:
  - Alice - wants to send Bob some initial data using encryption and also establish a shared secret key for future secure communitation
  - Bob - wants to allow parties like Alice to establish a shared secret key with him and send encrypted data even if he is offline
  - Server - can store messages from Alice to Bob which the latter can later retrieve, it also allows Bob publish some data for Alice to use
- 3 phases:
  + *Server key upload*
    - Bob uploads a set of elliptic curve public keys to server containing:
      - identity public key $"idpk"_B$
      - mid-term signed public key $"mtpk"_B$
      - a set of one-time public keys ${"otpk"_B^((i))}_(i=1)^N$
    - Bob only needs to upload it's identity public key once
    - more one-time keys can (and must) be uploaded at other times
    - mid-term also should be replaced e.g once a month
  + *Sending the initial message*
    - Alice contacts a server and receives identity public key $"idpk"_B$, mid-term public key $"mtpk"_B$, and one of the one-time keys $"otpk"_B$
    - server deletes that one-time key
    - Alice verifies the signed mid-term key and aborts the protocol if it failes
    - Alice generates an ephemeral key pair with public key $"epk"_A$
    - Alice computes the shared secret (using her private keys):
      $
        "ms"_(A B) = "DH"("idsk"_A, "mtpk"_B) parallel "DH"("esk"_A, "idpk"_B) parallel "DH"("esk"_A, "mtpk"_B) parallel "DH"("esk"_A, "otpk"_B)
      $
    - it is later formatted to:
      $
        "ms" = "KDF"("ms"_(A B))
      $
    - $"DH"$ - Diffie-Hellman key exchange on an elliptic curve
    - Alice sends her identity and ephemeral keys $"idpk"_A$, $"epk"_A$, index of Bob's one time key that she used and an AEAD using $"ms"$ as an encryption key, of an initial message containing the additional data $"AD" = E("idpk"_A) parallel E("idpk"_B)$
    - after all that (KAT), Alice may continue using $"ms"$ or keys derived from it within the X3DH protocol
  + *Recovering the initial message*
    - Bob receives Alice's initial message and loads his corresponding private keys $"idsk"_B$, $"mtsk"_B$ and $"otsk"_B$
    - together with $"idpk"_A$ and $"epk"_A$ reconstructs the $"ms"$ and $"AD"$
    - finally, Bob attempts to decrypt the initial ciphertext using $"ms"$ and $"AD"$, if it failes to decrypt the protocol is aborted and $"ms"$ deleted

== Double Ratchet Mechanism

- ratchet in cryptography - an algorithm that only moves forward, one step at a time and with no repetitions
- we have to map a message to two-dimenshional stage $(x, y)$
  - $x$ is incremented every time Alice or Bob start a new sequence of messages
  - $y$ keeps track of number of messages sent during each level $x$
#image("/assets/image-16.png")

=== Asymmetric Ratchet

- uses public keys of communicating parties
- at each level $x$ a new assymetric ratchet consisting of KDF will be triggered
- $"KDF"_1$ will take as input the root key of previous level $"rk"^((x-1))$, and a freshly exchange Diffie-Hellman key $"DK"."key"^((x))$
- it outputs the root key for the current level $"rk"^((x))$ with a chain key $"ck"^((x, 0))$
- the latter will serve as a seed to encrypt the messages at level $x$
#image("/assets/image-17.png")

=== Symmetric Ratchet

- it is triggered every time current sender sends a new message (while responder is silent)
- it takes a chain key $"ck"^((x, 0))$, runs KDF on it ($"KDF"_2$)
- it outputs a message key $k^((x, 0))$ to encrypt a message at $(x, 0)$ and chain key $"ck"^((x, 1))$, which in turn will be used as input for next symmetric ratchet (if sender keeps producing messages before receiving a reply)
- if receiver replies, $y arrow.l 0$ and $x arrow.l x + 1$, triggering both ratchets once again

== Signal protocol

- 3 steps:
  - one-time user registration - run once in the lifetime of a user in system
  - new-session initialization - run once per new session
  - double ratchet mechanism - run every time user replies to the message

=== Keys

- again 3 keys:
  - identity key - long term
  - mid-term key
  - several one-time use keys
#image("/assets/image-18.png")

=== User registration

- user uploads:
  - unique identifier (e.g phone number)
  - several one-time public keys ${"otpk"_U^((i))}_(i=1)^N$
  - long-term identifty public key $"idpk"_U$
  - mid-term public key $"mtpk"_U$

=== Session initialization (X3DH handshake)

- Alice wants a session with Bob
- Alice sends to the server Bob's identifier (phone number)
- server answers with Bob's identity, mid-term and one-time public keys
- server deletes the returned one-time keys so there is no reuse
- Alice generates ephemeral key pair and with her identity secret keys computes:
  $
    "ms"_(A B) = "mtpk"_B^("idsk"_A) parallel "idpk"_B^("esk"_A) parallel "mtpk"_B^("esk"_A) parallel "otpk"_B^("esk"_A)
  $
- it is put through $"KDF"$
- Bob retrieves master secret through:
  $
    "ms"_(A B) = "idpk"_A^("mtsk"_B) parallel "epk"_A^("idsk"_B) parallel "epk"_A^("mtsk"_B) parallel "epk"_A^("otsk"_B)
  $