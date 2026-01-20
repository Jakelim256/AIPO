---
title: ES Index 명명 규칙
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/storage"
---
# ES Index 명명 규칙

## TL;DR

ES **인덱스 명명 패턴**과 날짜 필드 이해 가이드입니다.

- **패턴**: `{chain}_{entity_type}_{backfill_date}_{starting_date}`
- **핵심 규칙**: **starting_date만 확정**, 종료일은 ES 쿼리로 확인 필요
- **주의**: **backfill_date**(from...to...)는 데이터팀 기록용이므로 Investigation API는 무시

## 현재 PRD 기준 ES index

index                                                                             creation.date.string
tron_mainnet_to_address_top_token_100                                             2025-07-31T05:54:37.796Z
tron_mainnet_to_address_top_counterparty_100                                      2025-07-31T05:54:38.959Z
tron_mainnet_to_address_token_address_daily_histogram_live_20250721               2025-08-05T08:26:22.275Z
tron_mainnet_to_address_token_address_daily_histogram__20240627                   2025-07-31T15:46:43.405Z
tron_mainnet_to_address_token_address_daily_histogram__20240101                   2025-07-30T16:07:33.644Z
tron_mainnet_to_address_token_address_daily_histogram_2025020120250720_20250712   2025-08-01T12:35:53.157Z
tron_mainnet_to_address_token_address_daily_histogram_2025020120250720_20250201   2025-07-31T05:47:42.791Z
tron_mainnet_to_address_token_address_daily_histogram_2024080120250131_20241230   2025-08-01T12:00:06.848Z
tron_mainnet_to_address_token_address_daily_histogram_2024080120250131_20240801   2025-07-31T05:47:26.106Z
tron_mainnet_to_address_daily_histogram_live_20250721                             2025-08-05T08:26:23.564Z
tron_mainnet_to_address_daily_histogram_from20241101to20250720_20250711           2025-08-02T12:11:20.677Z
tron_mainnet_to_address_daily_histogram_from20241101to20250720_20241101           2025-08-01T05:11:24.695Z
tron_mainnet_to_address_daily_histogram_from20240201to20241031_20241023           2025-08-02T11:19:37.261Z
tron_mainnet_to_address_daily_histogram_from20240201to20241031_20240201           2025-08-01T05:11:27.139Z
tron_mainnet_to_address_daily_histogram_from20230601to20240131_20230601           2025-08-01T05:11:21.044Z
tron_mainnet_to_address_daily_histogram_from20220901to20230531_20230511           2025-08-02T14:28:42.118Z
tron_mainnet_to_address_daily_histogram_from20220901to20230531_20220901           2025-08-01T05:11:34.192Z
tron_mainnet_to_address_daily_histogram__20220619                                 2025-08-02T06:38:15.297Z
tron_mainnet_to_address_daily_histogram__20210827                                 2025-07-31T20:24:07.397Z
tron_mainnet_to_address_daily_histogram__20180625                                 2025-07-30T16:10:02.030Z
tron_mainnet_fungible_token                                                       2025-07-23T01:06:38.266Z
tron_mainnet_from_address_top_token_100                                           2025-07-31T05:54:37.626Z
tron_mainnet_from_address_top_counterparty_100                                    2025-07-31T05:54:38.492Z
tron_mainnet_from_address_token_address_daily_histogram_live_20250721             2025-08-05T08:26:23.069Z
tron_mainnet_from_address_token_address_daily_histogram__20240614                 2025-07-31T17:11:17.471Z
tron_mainnet_from_address_token_address_daily_histogram__20240101                 2025-07-30T16:07:35.867Z
tron_mainnet_from_address_token_address_daily_histogram_2025020120250720_20250528 2025-08-01T14:36:08.587Z
tron_mainnet_from_address_token_address_daily_histogram_2025020120250720_20250201 2025-07-31T05:47:40.705Z
tron_mainnet_from_address_token_address_daily_histogram_2024080120250131_20241208 2025-08-01T11:59:28.903Z
tron_mainnet_from_address_token_address_daily_histogram_2024080120250131_20240801 2025-07-31T05:47:22.938Z
tron_mainnet_from_address_to_address_daily_histogram_live_20250923                2025-09-25T00:02:50.377Z
tron_mainnet_from_address_to_address_daily_histogram_live_20250721                2025-08-05T08:26:22.540Z
tron_mainnet_from_address_to_address_daily_histogram__20240619                    2025-08-01T23:04:03.686Z
tron_mainnet_from_address_to_address_daily_histogram__20240404                    2025-07-31T17:27:42.195Z
tron_mainnet_from_address_to_address_daily_histogram__20240102                    2025-07-30T16:07:40.645Z
tron_mainnet_from_address_to_address_daily_histogram_2025020120250720_20250604    2025-08-02T18:04:34.335Z
tron_mainnet_from_address_to_address_daily_histogram_2025020120250720_20250405    2025-08-01T11:33:12.481Z
tron_mainnet_from_address_to_address_daily_histogram_2025020120250720_20250201    2025-07-31T05:47:38.836Z
tron_mainnet_from_address_to_address_daily_histogram_2024080120250131_20241214    2025-08-02T15:01:36.081Z
tron_mainnet_from_address_to_address_daily_histogram_2024080120250131_20241009    2025-08-01T09:27:32.203Z
tron_mainnet_from_address_to_address_daily_histogram_2024080120250131_20240801    2025-07-31T05:47:22.710Z
tron_mainnet_from_address_daily_histogram_live_20250721                           2025-08-05T08:26:18.231Z
tron_mainnet_from_address_daily_histogram_from20250401to20250720_20250401         2025-08-01T05:11:23.895Z
tron_mainnet_from_address_daily_histogram_from20241201to20250331_20241201         2025-08-01T05:11:26.471Z
tron_mainnet_from_address_daily_histogram_from20240701to20241130_20241119         2025-08-02T13:18:23.876Z
tron_mainnet_from_address_daily_histogram_from20240701to20241130_20240701         2025-08-01T05:11:32.798Z
tron_mainnet_from_address_daily_histogram_from20240101to20240630_20240621         2025-08-02T15:47:59.437Z
tron_mainnet_from_address_daily_histogram_from20240101to20240630_20240101         2025-08-01T05:11:44.215Z
tron_mainnet_from_address_daily_histogram_from20230501to20231231_20231110         2025-08-02T11:50:26.223Z
tron_mainnet_from_address_daily_histogram_from20230501to20231231_20230501         2025-08-01T05:11:27.432Z
tron_mainnet_from_address_daily_histogram_from20220901to20230430_20230309         2025-08-02T16:34:08.329Z
tron_mainnet_from_address_daily_histogram_from20220901to20230430_20220901         2025-08-01T05:11:24.845Z
tron_mainnet_from_address_daily_histogram__20220217                               2025-07-31T22:51:31.517Z
tron_mainnet_from_address_daily_histogram__20180625                               2025-07-30T16:10:01.748Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20251025           2025-10-25T19:01:41.971Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20251024           2025-10-26T00:02:06.857Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20251011           2025-10-21T20:04:37.405Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20251004           2025-10-06T00:02:02.696Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20251001           2025-10-21T08:24:54.276Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250918           2025-09-18T11:03:00.938Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250912           2025-09-22T06:54:28.313Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250903           2025-09-03T23:02:59.802Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250902           2025-09-04T00:02:35.078Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250819           2025-08-19T06:02:39.767Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250818           2025-08-20T00:01:59.490Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250803           2025-08-05T04:27:26.743Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250720           2025-08-06T04:11:37.971Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250718           2025-07-28T07:28:10.204Z
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250701           2025-07-23T05:11:38.631Z
tron_mainnet_blockchain_transfer_action_from20250601to20250630_20250617           2025-07-28T02:12:28.826Z
tron_mainnet_blockchain_transfer_action_from20250601to20250630_20250601           2025-07-23T05:11:34.231Z
tron_mainnet_blockchain_transfer_action_from20250501to20250531_20250517           2025-07-27T13:27:51.301Z
tron_mainnet_blockchain_transfer_action_from20250501to20250531_20250501           2025-07-23T05:11:39.643Z
tron_mainnet_blockchain_transfer_action_from20250401to20250430_20250418           2025-07-27T01:14:28.445Z
tron_mainnet_blockchain_transfer_action_from20250401to20250430_20250401           2025-07-23T05:11:41.940Z
tron_mainnet_blockchain_transfer_action_from20250301to20250331_20250317           2025-07-27T12:16:36.524Z
tron_mainnet_blockchain_transfer_action_from20250301to20250331_20250301           2025-07-23T05:11:36.580Z
tron_mainnet_blockchain_transfer_action_from20250201to20250228_20250220           2025-07-27T00:55:27.763Z
tron_mainnet_blockchain_transfer_action_from20250201to20250228_20250201           2025-07-23T05:11:35.741Z
tron_mainnet_blockchain_transfer_action_from20250101to20250131_20250120           2025-07-27T12:34:02.558Z
tron_mainnet_blockchain_transfer_action_from20250101to20250131_20250101           2025-07-23T05:10:49.287Z
tron_mainnet_blockchain_transfer_action_from20241201to20212531_20241219           2025-07-27T11:06:53.545Z
tron_mainnet_blockchain_transfer_action_from20241201to20212531_20241201           2025-07-23T08:57:19.665Z
tron_mainnet_blockchain_transfer_action_from20241101to20241130_20241119           2025-07-28T02:21:48.505Z
tron_mainnet_blockchain_transfer_action_from20241101to20241130_20241101           2025-07-23T08:57:21.727Z
tron_mainnet_blockchain_transfer_action_from20241001to20241031_20241019           2025-07-27T05:51:26.495Z
tron_mainnet_blockchain_transfer_action_from20241001to20241031_20241001           2025-07-23T08:57:22.526Z
tron_mainnet_blockchain_transfer_action_from20240901to20240930_20240920           2025-07-28T17:16:18.833Z
tron_mainnet_blockchain_transfer_action_from20240901to20240920_20240919           2025-08-05T21:56:51.423Z
tron_mainnet_blockchain_transfer_action_from20240901to20240920_20240901           2025-08-05T10:26:01.197Z
tron_mainnet_blockchain_transfer_action_from20240801to20240831_20240820           2025-07-27T13:26:24.659Z
tron_mainnet_blockchain_transfer_action_from20240801to20240831_20240801           2025-07-23T08:57:24.806Z
tron_mainnet_blockchain_transfer_action_from20240701to20240731_20240720           2025-07-27T16:14:21.297Z
tron_mainnet_blockchain_transfer_action_from20240701to20240731_20240701           2025-07-23T08:30:51.136Z
tron_mainnet_blockchain_transfer_action_from20240601to20240630_20240620           2025-07-27T17:23:08.041Z
tron_mainnet_blockchain_transfer_action_from20240601to20240630_20240601           2025-07-23T08:30:48.307Z
tron_mainnet_blockchain_transfer_action_from20240501to20240531_20240522           2025-07-27T17:48:54.896Z
tron_mainnet_blockchain_transfer_action_from20240501to20240531_20240501           2025-07-23T08:30:49.193Z
tron_mainnet_blockchain_transfer_action_from20240401to20240430_20240424           2025-07-28T00:24:00.273Z
tron_mainnet_blockchain_transfer_action_from20240401to20240430_20240401           2025-07-23T08:30:45.749Z
tron_mainnet_blockchain_transfer_action_from20240301to20240331_20240323           2025-07-27T15:38:06.446Z
tron_mainnet_blockchain_transfer_action_from20240301to20240331_20240301           2025-07-23T08:30:38.458Z
tron_mainnet_blockchain_transfer_action_from20240201to20240228_20240228           2025-08-06T06:43:49.781Z
tron_mainnet_blockchain_transfer_action_from20240201to20240228_20240201           2025-07-23T08:30:45.579Z
tron_mainnet_blockchain_transfer_action_from20240101to20240131_20240127           2025-07-27T20:12:38.771Z
tron_mainnet_blockchain_transfer_action_from20240101to20240131_20240101           2025-07-23T08:30:33.008Z
tron_mainnet_blockchain_trade_action__20240101                                    2025-07-23T01:22:42.843Z
tron_mainnet_blockchain_protocol_deployment                                       2025-07-23T01:08:06.967Z
tron_mainnet_blockchain_bridge_withdraw_action__20240101                          2025-07-23T01:23:44.985Z
tron_mainnet_blockchain_bridge_deposit_action__20240101                           2025-07-23T01:24:09.808Z
tron_mainnet_blockchain_account                                                   2025-07-23T01:07:20.393Z
native_token                                                                      2025-08-05T10:11:05.416Z
ethereum_mainnet_to_address_top_token_100                                         2025-07-31T05:54:37.398Z
ethereum_mainnet_to_address_top_counterparty_100                                  2025-07-31T05:54:38.283Z
ethereum_mainnet_to_address_token_address_daily_histogram_live_20250721           2025-08-05T08:26:20.891Z
ethereum_mainnet_to_address_token_address_daily_histogram__20250227               2025-07-31T18:55:51.562Z
ethereum_mainnet_to_address_token_address_daily_histogram__20240101               2025-07-30T16:07:35.252Z
ethereum_mainnet_to_address_daily_histogram_live_20250721                         2025-08-05T08:26:19.779Z
ethereum_mainnet_to_address_daily_histogram__20230923                             2025-08-03T10:36:17.067Z
ethereum_mainnet_to_address_daily_histogram__20211009                             2025-08-02T07:59:54.313Z
ethereum_mainnet_to_address_daily_histogram__20191017                             2025-07-31T21:31:20.129Z
ethereum_mainnet_to_address_daily_histogram__20150807                             2025-07-30T16:10:00.930Z
ethereum_mainnet_to_address_daily_histogram_2024020120250720_20240201             2025-08-02T01:09:30.854Z
ethereum_mainnet_fungible_token                                                   2025-07-23T01:05:54.212Z
ethereum_mainnet_from_address_top_token_100                                       2025-07-31T05:54:37.184Z
ethereum_mainnet_from_address_top_counterparty_100                                2025-07-31T05:54:38.001Z
ethereum_mainnet_from_address_token_address_daily_histogram_live_20250721         2025-08-05T08:26:19.850Z
ethereum_mainnet_from_address_token_address_daily_histogram__20250625             2025-07-31T20:39:31.548Z
ethereum_mainnet_from_address_token_address_daily_histogram__20240101             2025-07-30T16:07:35.931Z
ethereum_mainnet_from_address_to_address_daily_histogram_live_20250721            2025-08-05T08:26:23.316Z
ethereum_mainnet_from_address_to_address_daily_histogram__20250619                2025-08-01T23:50:08.780Z
ethereum_mainnet_from_address_to_address_daily_histogram__20240928                2025-07-31T17:07:48.250Z
ethereum_mainnet_from_address_to_address_daily_histogram__20240101                2025-07-30T16:07:35.185Z
ethereum_mainnet_from_address_daily_histogram_live_20250721                       2025-08-05T08:26:19.501Z
ethereum_mainnet_from_address_daily_histogram__20230620                           2025-08-02T11:10:48.580Z
ethereum_mainnet_from_address_daily_histogram__20210309                           2025-07-31T23:46:35.406Z
ethereum_mainnet_from_address_daily_histogram__20150807                           2025-07-30T16:10:01.037Z
ethereum_mainnet_from_address_daily_histogram_2024020120250720_20240201           2025-08-02T01:09:29.474Z
ethereum_mainnet_blockchain_transfer_action_from20250701to20250720_20251007       2025-10-07T09:02:34.302Z
ethereum_mainnet_blockchain_transfer_action_from20250701to20250720_20251006       2025-10-08T00:02:20.097Z
ethereum_mainnet_blockchain_transfer_action_from20250701to20250720_20250912       2025-09-12T17:02:18.884Z
ethereum_mainnet_blockchain_transfer_action_from20250701to20250720_20250824       2025-08-25T02:02:13.476Z
ethereum_mainnet_blockchain_transfer_action_from20250701to20250720_20250731       2025-08-04T06:19:56.306Z
ethereum_mainnet_blockchain_transfer_action_from20250701to20250720_20250701       2025-07-25T18:09:56.993Z
ethereum_mainnet_blockchain_transfer_action_from20250601to20250630_20250601       2025-07-25T18:08:29.722Z
ethereum_mainnet_blockchain_transfer_action_from20250521to20250531_20250521       2025-07-25T17:44:43.135Z
ethereum_mainnet_blockchain_transfer_action_from20250511to20250520_20250511       2025-07-25T17:44:33.233Z
ethereum_mainnet_blockchain_transfer_action_from20250501to20250531_20250501       2025-07-25T18:08:23.796Z
ethereum_mainnet_blockchain_transfer_action_from20250421to20250430_20250421       2025-07-25T17:58:26.028Z
ethereum_mainnet_blockchain_transfer_action_from20250411to20250420_20250411       2025-07-25T17:58:19.332Z
ethereum_mainnet_blockchain_transfer_action_from20250401to20250410_20250401       2025-07-25T17:57:41.168Z
ethereum_mainnet_blockchain_transfer_action_from20250321to20250331_20250321       2025-07-25T16:50:08.233Z
ethereum_mainnet_blockchain_transfer_action_from20250311to20250320_20250311       2025-07-25T16:50:17.641Z
ethereum_mainnet_blockchain_transfer_action_from20250301to20250310_20250301       2025-07-25T16:50:24.339Z
ethereum_mainnet_blockchain_transfer_action_from20250215to20250228_20250215       2025-07-25T16:46:20.909Z
ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201       2025-07-25T16:46:11.458Z
ethereum_mainnet_blockchain_transfer_action_from20250116to20250131_20250116       2025-07-25T16:43:46.920Z
ethereum_mainnet_blockchain_transfer_action_from20250101to20250115_20250101       2025-07-25T16:43:38.941Z
ethereum_mainnet_blockchain_transfer_action_from20241216to20241231_20241216       2025-07-25T16:41:16.218Z
ethereum_mainnet_blockchain_transfer_action_from20241201to20241215_20241201       2025-07-25T16:41:07.870Z
ethereum_mainnet_blockchain_transfer_action_from20241116to20241130_20241116       2025-07-25T16:39:04.647Z
ethereum_mainnet_blockchain_transfer_action_from20241101to20241115_20241101       2025-07-25T16:38:57.695Z
ethereum_mainnet_blockchain_transfer_action_from20241016to20241031_20241016       2025-07-25T16:36:56.025Z
ethereum_mainnet_blockchain_transfer_action_from20241001to20241015_20241001       2025-07-25T16:37:02.834Z
ethereum_mainnet_blockchain_transfer_action_from20240916to20240930_20240916       2025-07-25T16:34:46.289Z
ethereum_mainnet_blockchain_transfer_action_from20240901to20240915_20240901       2025-07-25T16:34:38.664Z
ethereum_mainnet_blockchain_transfer_action_from20240816to20240831_20240816       2025-07-25T16:32:48.920Z
ethereum_mainnet_blockchain_transfer_action_from20240801to20240815_20240801       2025-07-25T16:32:40.866Z
ethereum_mainnet_blockchain_transfer_action_from20240716to20240731_20240716       2025-07-25T16:30:21.686Z
ethereum_mainnet_blockchain_transfer_action_from20240701to20240715_20240701       2025-07-25T16:30:09.590Z
ethereum_mainnet_blockchain_transfer_action_from20240616to20240630_20240616       2025-07-25T16:26:59.999Z
ethereum_mainnet_blockchain_transfer_action_from20240601to20240615_20240601       2025-07-25T16:26:52.454Z
ethereum_mainnet_blockchain_transfer_action_from20240516to20240531_20240516       2025-07-25T16:21:21.471Z
ethereum_mainnet_blockchain_transfer_action_from20240501to20240515_20240501       2025-07-25T16:21:34.948Z
ethereum_mainnet_blockchain_transfer_action_from20240416to20240430_20240416       2025-07-25T16:17:19.631Z
ethereum_mainnet_blockchain_transfer_action_from20240401to20240415_20240401       2025-07-25T16:16:59.674Z
ethereum_mainnet_blockchain_transfer_action_from20240316to20240331_20240316       2025-07-25T16:13:16.469Z
ethereum_mainnet_blockchain_transfer_action_from20240301to20240315_20240301       2025-07-25T16:12:53.175Z
ethereum_mainnet_blockchain_transfer_action_from20240215to20240228_20240215       2025-07-25T16:05:25.309Z
ethereum_mainnet_blockchain_transfer_action_from20240201to20240214_20240201       2025-07-25T16:05:00.956Z
ethereum_mainnet_blockchain_transfer_action_from20240116to20240131_20240116       2025-07-25T16:01:02.494Z
ethereum_mainnet_blockchain_transfer_action_from20240101to20240115_20240101       2025-07-25T15:55:21.787Z
ethereum_mainnet_blockchain_transfer_action__20251028                             2025-10-29T00:31:53.639Z
ethereum_mainnet_blockchain_trade_action__20250127                                2025-07-27T10:31:23.813Z
ethereum_mainnet_blockchain_trade_action__20240101                                2025-07-23T01:42:11.369Z
ethereum_mainnet_blockchain_protocol_deployment                                   2025-07-23T01:07:52.962Z
ethereum_mainnet_blockchain_bridge_withdraw_action__20240101                      2025-07-23T01:43:23.430Z
ethereum_mainnet_blockchain_bridge_deposit_action__20240101                       2025-07-23T01:44:05.311Z
ethereum_mainnet_blockchain_account                                               2025-07-25T12:35:20.559Z
entity_tag                                                                        2025-08-05T10:31:40.113Z
bitcoin_mainnet_utxo_record__20250201                                             2025-09-16T10:07:45.197Z
bitcoin_mainnet_utxo_record__20241227                                             2025-10-01T07:45:54.926Z
bitcoin_mainnet_utxo_record__20240606                                             2025-10-01T07:51:51.021Z
bitcoin_mainnet_utxo_record__20240101                                             2025-09-25T07:11:26.270Z
bitcoin_mainnet_utxo_move_action__20250201                                        2025-09-11T09:11:57.100Z
bitcoin_mainnet_utxo_move_action__20250101                                        2025-09-25T07:11:53.941Z
bitcoin_mainnet_utxo_move_action__20240101                                        2025-09-25T07:53:12.477Z
bitcoin_mainnet_spent_utxo_record__20250201                                       2025-09-11T08:52:29.109Z
bitcoin_mainnet_spent_utxo_record__20241201                                       2025-09-30T06:59:16.314Z
bitcoin_mainnet_spent_utxo_record__20241101                                       2025-09-30T07:00:16.254Z
bitcoin_mainnet_spent_utxo_record__20241001                                       2025-09-30T07:01:16.563Z
bitcoin_mainnet_spent_utxo_record__20240901                                       2025-09-30T07:02:18.253Z
bitcoin_mainnet_spent_utxo_record__20240801                                       2025-09-30T07:03:15.923Z
bitcoin_mainnet_spent_utxo_record__20240701                                       2025-09-30T07:04:15.582Z
bitcoin_mainnet_spent_utxo_record__20240601                                       2025-09-30T07:05:19.554Z
bitcoin_mainnet_spent_utxo_record__20240501                                       2025-09-30T07:06:18.336Z
bitcoin_mainnet_spent_utxo_record__20240401                                       2025-09-30T07:07:17.538Z
bitcoin_mainnet_spent_utxo_record__20240301                                       2025-09-30T07:08:18.424Z
bitcoin_mainnet_spent_utxo_record__20240201                                       2025-09-30T07:09:19.454Z
bitcoin_mainnet_spent_utxo_record__20240101                                       2025-09-30T07:10:22.460Z
bitcoin_mainnet_blockchain_account                                                2025-09-11T09:11:08.802Z
bitcoin_mainnet_account_asset_movement__20250201                                  2025-09-11T08:52:30.608Z
bitcoin_mainnet_account_asset_movement__20250101                                  2025-09-30T08:08:03.197Z
bitcoin_mainnet_account_asset_movement__20241201                                  2025-09-30T08:09:03.464Z
bitcoin_mainnet_account_asset_movement__20241101                                  2025-09-30T08:10:11.393Z
bitcoin_mainnet_account_asset_movement__20241001                                  2025-09-30T08:11:07.476Z
bitcoin_mainnet_account_asset_movement__20240901                                  2025-09-30T08:12:09.076Z
bitcoin_mainnet_account_asset_movement__20240801                                  2025-09-30T08:13:06.992Z
bitcoin_mainnet_account_asset_movement__20240701                                  2025-09-30T08:14:08.416Z
bitcoin_mainnet_account_asset_movement__20240601                                  2025-09-30T08:15:08.538Z
bitcoin_mainnet_account_asset_movement__20240501                                  2025-09-30T08:16:08.665Z
bitcoin_mainnet_account_asset_movement__20240401                                  2025-09-30T08:17:07.264Z
bitcoin_mainnet_account_asset_movement__20240301                                  2025-09-30T08:18:14.412Z
bitcoin_mainnet_account_asset_movement__20240201                                  2025-09-30T08:19:13.976Z
bitcoin_mainnet_account_asset_movement__20240101                                  2025-09-30T08:20:16.146Z


## 규칙

### 인덱스 명명 패턴 (모든 체인 공통)
```
{chain}_{entity_type}_{(optional)backfill_date}_{starting_date}
```

### 구성 요소

**1. backfill_date (optional, 데이터팀 전용)**
- 형식: `from{YYYYMMDD}to{YYYYMMDD}` 또는 비어있음 (없으면 `__`)
- 용도: 데이터팀의 backfill 작업 기록
- **Investigation API는 이 부분을 무시함** (사용하지 않음)
- 예시:
  - Backfill 있음: `_from20240101to20240115_`
  - Backfill 없음: `__` (언더스코어 2개 연속)

**2. starting_date (필수, Investigation API 사용)**
- 형식: `{YYYYMMDD}`
- 용도: 인덱스의 시작 날짜
- **Investigation API가 사용하는 유일한 날짜 정보**

**3. 실제 데이터 종료일**
- **인덱스명에서는 알 수 없음**
- Elasticsearch 쿼리 (max aggregation)로 확인 필요
- 최신 인덱스는 계속 데이터가 추가되므로 종료일이 가변적

### 예시

#### Ethereum (Backfill 있음)
```
ethereum_mainnet_blockchain_transfer_action_from20240101to20240115_20240101
└─────────┬─────────┘ └──────┬──────┘ └─────────┬─────────┘ └───┬───┘
        chain           entity_type        backfill (무시)    starting_date

설명:
- starting_date: 2024-01-01 (확정)
- 실제 데이터 종료일: ES 쿼리로 확인 필요 (예: 2024-01-15)
- backfill date (from20240101to20240115)는 데이터팀 기록용, 우리는 무시
```

#### Bitcoin (Backfill 없음, 아직 backfill 작업 안 함)
```
bitcoin_mainnet_account_asset_movement__20240101
└────┬────┘ └─────────┬─────────┘ └┘ └───┬───┘
   chain          entity_type       빈공간  starting_date

설명:
- starting_date: 2024-01-01 (확정)
- 실제 데이터 종료일: ES 쿼리로 확인 필요 (예: 2024-01-31 또는 그 이상)
- backfill date 없음 (아직 backfill 안 함) → __ (언더스코어 2개)
- 향후 backfill 시: bitcoin_mainnet_account_asset_movement_from20240101to20240131_20240101 가능
```

### ⚠️ 중요: 데이터 범위 확인 방법

**잘못된 방법:**
```
❌ bitcoin_mainnet_account_asset_movement__20240101
   → 20240101 ~ 20240131 데이터라고 추측 (틀림!)

❌ ethereum_mainnet_blockchain_transfer_action_from20240101to20240115_20240101
   → from...to... 부분을 데이터 범위로 사용 (틀림!)
```

**올바른 방법:**
```
✅ starting_date (20240101)만 확정
✅ 실제 종료일은 ES max aggregation으로 조회
✅ 최신 인덱스는 종료일이 계속 변경됨
```

**ES 쿼리 예시:**
```json
GET /bitcoin_mainnet_account_asset_movement__20240101/_search
{
  "size": 0,
  "aggs": {
    "max_date": {
      "max": { "field": "predicates.value_date" }
    }
  }
}
// 결과: 실제 최대 날짜 확인 (예: 2024-01-31 또는 2024-02-15 등)
```

---

## 다음 단계

- ES 데이터 저장 구조 파악하려면 → [데이터 모델](./data-model.md)
- 인덱스 최적화 전략 이해가 필요하면 → [인덱스 최적화](./optimization.md)
- 실제 구현 코드 확인하려면 → [쿼리 최적화 구현](./query-optimization-implementation.md)
