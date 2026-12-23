test_that("types", {
  expect_equal(length(record_types), 63)
  expect_equal(length(report_types), 90)
})
test_that("pagination and passthrough no retry", {
  seen <- character(0)
  bodies <- list(
    list(200, list(), '{"data":[{"id":"1"}],"nextCursor":"page2"}'),
    list(200, list(), '{"data":[{"id":"2"}],"nextCursor":null}'),
    list(503, list(), '{"error":{"code":"X","message":"m","fix":"f","guideUrl":"g","details":{"requestId":"r"}}}')
  )
  transport <- function(method, url, headers, payload) {
    seen <<- c(seen, paste(method, url, "key=", headers["Idempotency-Key"]))
    r <- bodies[[1]]; bodies <<- bodies[-1]; r
  }
  client <- deskline_client("https://example.test", "test-key", transport = transport)
  all <- list_all_records(client, "conn_1", "customers")
  expect_equal(length(all), 2)
  expect_error(raw_qbxml(client, "conn_1", list(qbxml = "<x/>")))
  expect_equal(length(seen), 3)
  expect_true(grepl("cursor=page2", seen[2], fixed = TRUE))
  expect_true(all(grepl("key= NA$", seen)))
})
test_that("version", {
  expect_equal(deskline_version, "0.1.0")
})
test_that("webhook signature", {
  ts <- as.integer(Sys.time())
  body <- "{\"id\":\"evt_1\"}"
  sig <- digest::hmac("whsec_test", paste0(ts, ".", body), "sha256")
  expect_true(verify_webhook_signature("whsec_test", body, paste0("t=", ts, ",v1=", sig)))
  expect_false(verify_webhook_signature("whsec_test", body, paste0("t=", ts, ",v1=deadbeef")))
  expect_false(verify_webhook_signature("", body, paste0("t=", ts, ",v1=", sig)))
})
test_that("bad auth error carries fields, no retry on 401", {
  calls <- 0
  transport <- function(method, url, headers, payload) {
    calls <<- calls + 1
    list(401, list(), '{"error":{"code":"UNAUTHORIZED","message":"bad key","fix":"check key","guideUrl":"https://deskline.dev/docs","details":{"requestId":"req_1"}}}')
  }
  client <- deskline_client("https://example.test", "bad", transport = transport)
  err <- tryCatch(list_customers(client, "conn_1"), deskline_error = function(e) e)
  expect_equal(err$status, 401)
  expect_equal(err$code, "UNAUTHORIZED")
  expect_equal(err$request_id, "req_1")
  expect_equal(calls, 1)
})
