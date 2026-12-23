# Deskline R SDK

R client for the Deskline unified API: connectors, Vault, REST
dispatch, normalized records, custom fields, reports, webhooks,
and change feed.

Install from R-universe:

```r
install.packages("deskline", repos = c("https://aidansowa.r-universe.dev", "https://cloud.r-project.org"))
```

Install status: available on R-universe, not yet on CRAN. CRAN
submissions reopen January 7, 2027, and this package will be
submitted then. After CRAN acceptance, install with
`install.packages("deskline")`.

```
client <- deskline_client("https://deskline.dev", Sys.getenv("DESKLINE_SECRET_KEY"))
page <- list_customers(client, Sys.getenv("DESKLINE_CONNECTION_ID"))
```

Writes send an idempotency key by default. List helpers paginate
with stable 24-hour cursors. Errors carry status, code, message,
fix, guide URL, request ID, and details. Webhook signatures verify
against the raw body. All record types have list, get, create,
and update methods. Void exists on the 12 posting types that
support it. Reports, inventory, attachments, webhooks, change
feed, custom-field definitions, enterprise, sample, status, and
API keys are included.
