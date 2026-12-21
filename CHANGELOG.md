# Changelog

## [1.4.2](https://github.com/udondan/marktguru/compare/v1.4.1...v1.4.2) (2026-12-21)


### Dependencies

* **deps:** update dependency @modelcontextprotocol/sdk to v1.32.3 ([#205](https://github.com/udondan/marktguru/issues/205)) ([8c450dd](https://github.com/udondan/marktguru/commit/8c450dd881dfbcc10c57a116e2f8f80561b50899))

## [1.4.1](https://github.com/udondan/marktguru/compare/v1.4.0...v1.4.1) (2026-12-02)


### Bug Fixes

* mark Marktguru text in MCP results as untrusted data ([#151](https://github.com/udondan/marktguru/issues/151)) ([9639647](https://github.com/udondan/marktguru/commit/963964783d21bf94d01709bc2a6c170b1bcc0061))
* require a serve token of at least 32 characters ([#149](https://github.com/udondan/marktguru/issues/149)) ([b674072](https://github.com/udondan/marktguru/commit/b674072b80a049bb3a8a325f10f9f924acb60334))
* write the config file with mode 0600 ([#148](https://github.com/udondan/marktguru/issues/148)) ([d42830f](https://github.com/udondan/marktguru/commit/d42830f1eddcec6f9b591aa18f66f85d9420f9a4))

## [1.4.0](https://github.com/udondan/marktguru/compare/v1.3.0...v1.4.0) (2026-11-27)


### Features

* describe what the MCP tool returns and when to use it ([#131](https://github.com/udondan/marktguru/issues/131)) ([6e04391](https://github.com/udondan/marktguru/commit/6e04391b43e1d41ffb2798a728c4f48d2462c1f8))

## [1.3.0](https://github.com/udondan/marktguru/compare/v1.2.0...v1.3.0) (2026-11-27)


### Features

* publish the MCP server to the MCP Registry ([#125](https://github.com/udondan/marktguru/issues/125)) ([a5cdb99](https://github.com/udondan/marktguru/commit/a5cdb99efb38051ef5df48726898578aa5d38082))

## [1.2.0](https://github.com/udondan/marktguru/compare/v1.1.0...v1.2.0) (2026-11-26)


### Features

* make Germany the default country ([#122](https://github.com/udondan/marktguru/issues/122)) ([d6579fa](https://github.com/udondan/marktguru/commit/d6579fae30cd9ea56b3df129be45739f6c1419f3))

## [1.1.0](https://github.com/udondan/marktguru/compare/v1.0.6...v1.1.0) (2026-11-26)


### Features

* add --json-full output with the complete API response ([#112](https://github.com/udondan/marktguru/issues/112)) ([b7e4144](https://github.com/udondan/marktguru/commit/b7e41441feb0c56361c6e593f066c4e9a1bae08b)), closes [#109](https://github.com/udondan/marktguru/issues/109)
* add descriptionLines to --json-full offers ([#114](https://github.com/udondan/marktguru/issues/114)) ([2256c5c](https://github.com/udondan/marktguru/commit/2256c5c67bab5c3522598320a1f00e988ad93bb3)), closes [#110](https://github.com/udondan/marktguru/issues/110)
* add mcp command with Docker image ([#116](https://github.com/udondan/marktguru/issues/116)) ([57089a7](https://github.com/udondan/marktguru/commit/57089a708975368e2bde3a5f951f589ebfda4947))
* add serve command with a local read-only HTTP API ([#115](https://github.com/udondan/marktguru/issues/115)) ([1a54217](https://github.com/udondan/marktguru/commit/1a54217ce0ffe62dfe2ddfe3d81cf095f08639bf)), closes [#111](https://github.com/udondan/marktguru/issues/111)
* rename the project and npm package to marktguru ([#117](https://github.com/udondan/marktguru/issues/117)) ([d420d5e](https://github.com/udondan/marktguru/commit/d420d5e0bdea0ebfd9061002ea51f50e8a62a8e1))

## [1.0.6](https://github.com/udondan/marktguru-cli/compare/v1.0.5...v1.0.6) (2026-11-16)


### Dependencies

* **deps:** update dependency commander to v15.1.0 ([#85](https://github.com/udondan/marktguru-cli/issues/85)) ([8a873d1](https://github.com/udondan/marktguru-cli/commit/8a873d1d40fc867d4ca4565da5d0ec1cc81fc6fd))

## [1.0.5](https://github.com/udondan/marktguru-cli/compare/v1.0.4...v1.0.5) (2026-11-02)


### Bug Fixes

* **deps:** override minimatch to patched version ([#59](https://github.com/udondan/marktguru-cli/issues/59)) ([0368be5](https://github.com/udondan/marktguru-cli/commit/0368be5b24313994e5a1eb31f26af53a6346d55b))

## [1.0.4](https://github.com/udondan/marktguru-cli/compare/v1.0.3...v1.0.4) (2026-10-26)

Only development dependencies were updated. Nothing changed for users.

## [1.0.3](https://github.com/udondan/marktguru-cli/compare/v1.0.2...v1.0.3) (2026-10-19)

Only development dependencies were updated. Nothing changed for users.

## [1.0.2](https://github.com/udondan/marktguru-cli/compare/v1.0.1...v1.0.2) (2026-10-13)

Only development dependencies were updated. Nothing changed for users.

## [1.0.1](https://github.com/udondan/marktguru-cli/compare/v1.0.0...v1.0.1) (2026-09-18)


### Miscellaneous Chores

* drop header-generator dependency ([fdb70d0](https://github.com/udondan/marktguru-cli/commit/fdb70d072693d2ac99c33ccc54060a61c13d40a1))

## [1.0.0](https://github.com/udondan/marktguru-cli/compare/v0.1.0...v1.0.0) (2026-09-17)


### Features

* add country selection for AT/DE support ([6f65c21](https://github.com/udondan/marktguru-cli/commit/6f65c216014e935f7cbfe168e2e4deff1326e6ab))
* add country selection for AT/DE support ([75c8873](https://github.com/udondan/marktguru-cli/commit/75c8873a661381d11c225400a41ad594c3af90c9))
* add tests for getApiBase ([f64c91c](https://github.com/udondan/marktguru-cli/commit/f64c91cc0106f9e4aaebe607d11a19b9143014a9))


### Bug Fixes

* clear API key when country changes in set-country ([8277f3f](https://github.com/udondan/marktguru-cli/commit/8277f3f28f0177b2617564b1e3d035496eef3d5d))
* keep --version in sync with the released version ([#13](https://github.com/udondan/marktguru-cli/issues/13)) ([95d2a73](https://github.com/udondan/marktguru-cli/commit/95d2a7373f5994fd92d6bad5e14eb89fd8eb1066))
* only report apiKeyCleared:true in JSON when a key was actually cleared ([beb63ac](https://github.com/udondan/marktguru-cli/commit/beb63ac1584e3b28bc05936c1969b7d8c7c6ca59))
* pass country to extractApiKey during auto-login in search ([d52f2cf](https://github.com/udondan/marktguru-cli/commit/d52f2cf28059922826958fedd8ea0e23c16db73f))
* validate country code before interpolating into URLs ([4ac9f76](https://github.com/udondan/marktguru-cli/commit/4ac9f76a7f4fcad0a5f9da829ffdfd5c856a1ca1))


### Miscellaneous Chores

* set up release-please, npm trusted publishing and publish as @udondan/marktguru-cli ([#2](https://github.com/udondan/marktguru-cli/issues/2)) ([4cf577e](https://github.com/udondan/marktguru-cli/commit/4cf577e30fe57269e9a344ad3483078424d884d3))
