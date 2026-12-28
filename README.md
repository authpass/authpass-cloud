# AuthPass Cloud

Backend application for [AuthPass Password Manager](https://authpass.app/).
Right now supports creating randomly generated email addresses which can
be used for sign up with services.

Right now users can generate arbitrary number of email addresses and can
retrieve all messages in those mailboxes. It is not (yet) possible
to reply from those addresses or forward them.

Basically. Not a lot to see here, move along. But make sure to check out 
[AuthPass](https://authpass.app/).

## Limits for emails

Emails which anybody can ask for without being signed in are counted for 24
hours. The configuration can change the limits, and a restart applies them:

```yaml
email:
  limits:
    perAddress: 15
    inTotal: 1000
    # For whoever asks for them:
    perSenderAndAddress: 5
    addressesPerSender: 30
    addressesPerSenderAndHour: 10
http:
  senderHeader: X-Real-IP
```

`senderHeader` is the header in which the proxy says who sent a request. The
proxy has to replace whatever a request says there itself, and every request has
to come through it. Without the header, or with an internal address in it, the
limits for a sender don't apply. IPv6 addresses count by their first 64 bits.

`/check/status` has the count in `sentEmail`. `isLimitNear` is true once half
of `inTotal` is used, so monitoring can warn before no email goes out.
`withoutSender` counts those without a known sender. If the header is
configured, monitoring should warn as soon as that isn't 0. Only on the first day
after configuring it, emails from before still count there.

## Codes for signing in

`POST /user/signin` sends an email with a link and a code, and gives the device
which asked a secret. `POST /user/signin/code` takes both and signs it in. The
link has the same code behind a `#` and leads to `https://in.authpass.app/signin`,
which the proxy has to send here, too. Older versions of AuthPass use
`/user/register`, which goes on as before.

`/check/status` has `signIn.isUnusual`, which monitoring should warn about: within
24 hours, 10 or more addresses had three or more wrong codes each.

## Changing the address of an account

`POST /user/email/change` sends a code to the new address, and `POST /user/code`
one to the current address. `POST /user/email/change/confirm` takes both, and the
address changes at once.

Without the code from the current address, it changes after three days. Only a
device which signed in with a code can ask for that. The current address gets an
email with a link to stop it, and so can every device of the account. Until then,
`GET /user` has the new address in `emailChange` and still the current one in
`emails`, as older versions of AuthPass expect only one there.

An account can ask for five new addresses a day.

## Deleting an account

`POST /user/code` sends a code for `deleteAccount`, and
`POST /user/account/delete` closes the account with it: every device is signed
out, and nobody gets to its vaults, also those with whom they are shared. Mail
still arrives. The web page `/user/delete` does the same with a link.

Without a code, the account closes after three days. As for a new address, only a
device which signed in with a code can ask for that, and the address and every
device can stop it. `GET /user` has it in `deletion`. Once the account closed,
the address gets another email. If that can't go out, it closes an hour later.

A closed account is erased after seven days. Until then, whoever signs in can take
it back. With `asksAboutDeleted`, `POST /user/signin/code` answers with
`deletedAccount`, and the key only works for `/user/account/restore` and
`/user/account/erase`. Without it, signing in takes the account back.

## Backend CI and releases

Pull requests and branch pushes (except `track-schema`) run the PostgreSQL
tests and Docker build in parallel with read-only repository access. Download
`backend-coverage` for LCOV, including partial results when tests fail.
`authpass_backend_<number>` contains the executable. The number embedded in
the binary is the build workflow's run number, stable across reruns. This
replaces the old Git notes counter and may differ from historical numbers.

Protect `master` and require both checks before merging. Only pushes to
protected `master` in `authpass/authpass-cloud` send coverage to Codecov.
The upload job uses GitHub OIDC and needs no stored upload token. Upload
errors fail that job independently of image and schema publication.

After the build and tests pass, separate jobs update `schema.sql` on
`track-schema` and push the tested revision's image to
`ghcr.io/authpass/authpass-backend:latest`. Each checks the current
branch tip before writing. Allow the repository's Actions token to update
`track-schema` and write the GHCR package. Keep fork workflows read-only.
If the one-day image artifact has expired, rerun the full workflow on the
current tip.

