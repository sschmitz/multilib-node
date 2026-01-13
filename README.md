# multilib-node
Docker images based on `node:lts` with `gcc-multilib` and `g++-multilib` installed.

These are intended to compile and run 32-bit programs on the amd64 architecture in [Forgejo](https://forgejo.org/) Actions workflows (which often require node to be installed in the container) or GitHub Actions workflows (which don't, but it doesn't hurt).
