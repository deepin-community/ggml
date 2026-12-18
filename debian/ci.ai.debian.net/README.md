# Submitting tests to ci.ai.debian.net

The following are instructions for submitting tests for this package to the debci
instance running at [ci.ai.debian.net](https://ci.ai.debian.net).

**Please do NOT submit tests to CI unless you are one of the package maintainers!**

Submitting the right tests means getting a lot of the details right. For example,
if you accidentally submit a test intended for AMD GPUs to a backend that only
has NVIDIA GPUs, you'll submit a test that can never pass or, in some case, might
be stuck in the queue forever.

## Step-by-step instructions

1. Generate an API key

   Visit [Manage keys](https://ci.ai.debian.net/user/ckk/keys) and generate a new
   key

2. Create a file `~/.config/debci/ci.ai.debian.net.conf`, with the following
   contents:

   ```
   header = "Auth-Key: <API key you just generated>
   url = "https://ci.ai.debian.net/api/v1/test/batch"
   ```

   This file should be readable only by you (do a `chmod 0600`)

3. Submit a tests like so (replace `tests.json` with the actual filename:

   $ curl --config ~/.config/debci/ci.ai.debian.net.conf --form tests=@<tests.json>
