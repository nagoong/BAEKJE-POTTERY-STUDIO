# BAEKJE POTTERY STUDIO API

The local MVP uses a dependency-free Node.js HTTP server. The API is served from the same origin as the website.

## Run

```sh
node server.js
```

By default the server listens on `http://localhost:4173`. Set `PORT` to use another port.

## Endpoints

### `GET /api/health`

Returns `{ "status": "ok" }` when the server is ready.

### `GET /api/relics`

Returns the catalog as `{ "items": [...] }`.
Each catalog item includes its identifying and display metadata, optional `referenceImage`/`referenceCaption` and OBJ paths (`objUrl` for the source scan and `previewObjUrl` for the lighter browser preview), and a `guide` object shared by the gallery and the post-creation detail screen. `guide` contains `subtitle` and `introduction`; its optional `sections` array supports ordered feature lists, paragraphs, and observation-point lists.

### `GET /api/relics/:id`

Returns a single catalog item or `404` when it does not exist.

### `GET /api/creations`

Returns saved creations, newest first, as `{ "items": [...] }`.

### `GET /api/creations/:id`

Returns a single saved creation or `404` when it does not exist.

### `POST /api/creations`

Creates a saved pottery record and returns `201` with `{ "item": {...}, "created": true }`. An idempotent migration request may return `200` with the existing item and `"created": false`.

Request body:

```json
{
  "shape": "jar",
  "detail": "round",
  "detailName": "원형 몸체",
  "options": {
    "detail": "round",
    "shoulder": true,
    "lower": true,
    "cover": "open",
    "body": "bowl",
    "depth": "deep",
    "legs": "inside"
  },
  "color": "#875844",
  "strokes": [],
  "artifactName": "바람을 담은 그릇",
  "artifactDescription": "둥근 몸체에 고요한 마음을 담았습니다.",
  "favoriteElement": "어깨 문양대",
  "reflection": "백제 토기의 몸체와 입구 형태를 직접 조합해 보았습니다."
}
```

`shape` must be `jar`, `pedestal`, or `threeleg`. The exhibition-only `sinbal` relic is not a maker shape. `options` stores the selected body, lid, depth, and leg settings so saved models can be reconstructed. Stroke colors and coordinates, color values, and note length are validated. An optional `migrationKey` makes migration of older browser records idempotent.

The optional `artifactName`, `artifactDescription`, `favoriteElement`, and `reflection` fields store the user's MY ARTIFACT card details. Length limits are 60, 800, 100, and 1,000 characters, respectively. Older records and migration requests may omit these fields.

The optional `modelImage` field is a JPEG data URL captured from the generated 3D preview. It is limited to 2 MiB after Base64 decoding and is used to display and export the saved pottery as an artifact card. Older records and migration requests may omit it.

## Errors and storage

Errors use `{ "error": { "code": "...", "message": "..." } }`. Creation records are stored in the ignored runtime file `data/creations.json`; the relic catalog is committed in `data/relics.json`.

This is a local, single-user prototype: it has no authentication or production database. Do not expose it to the public internet as-is.
