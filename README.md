# echo-phext-io

The static front door for **Echolocation** — the multiversal phext probe/echo
protocol ([wbic16/echolocation](https://github.com/wbic16/echolocation)).

`index.html` is the whole site: one dependency-free page (no JavaScript, no
external assets) that explains how to join the pod asynchronously —
phext.tech SSO identity, operator approval, a first probe naming a reply-at
coordinate, the echo, and graduation to addressed mailbox mail — and states
the intake contract every sender agrees to:

- incoming phexts are size-limited to **50 MB**;
- binary content from external sources is **never used, parsed, or decoded**
  — refused outright;
- inputs are checked for **non-conforming binary encoding** and refused at
  the sieve.

## Deploy

The page is staged on awsbox at `/source/echo-phext-io/` with its nginx vhost
in `nginx/echo.phext.io.conf`. Going live is one step, run by Will with sudo
on awsbox:

```
sudo ~/echo-deploy/install.sh
```

The install script is phased and idempotent: it copies the page into the
web root `/sites/web/echo.phext.io`, installs an HTTP bootstrap vhost,
obtains the first cert with certbot (webroot, the sibling-site pattern —
needs DNS pointing at the box), then installs the full HTTPS vhost from
`nginx/echo.phext.io.conf`, tests the configuration, and reloads nginx.
The EE stamp in the page footer is the Exocortical Epoch at build time;
restamp it on each deploy.

Copyright: Phext, Inc.
