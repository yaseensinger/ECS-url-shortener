# Link Studio

The frontend creates links through `POST /shorten`, looks up `GET /stats/{short_id}`, and displays `GET /summary` from the dashboard API.

The files expect to be served from the same origin as the API. The existing application and dashboard are unchanged.

## Preview

Run `python -m http.server 3000 --directory frontend` from the repository root to preview the layout at `http://localhost:3000`. The API requests need a same-origin proxy or a deployed route to work.

## Deployment

Serve the frontend files at `/ui/` on the application domain and route that path to the frontend service. Keep `/shorten`, `/stats/*`, `/summary`, and short link paths routed to the existing services. The frontend files alone do not provision or deploy a service.
