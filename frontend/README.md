# Frontend

Angular app of [MontrealFoodViolations](../README.md). Run these commands in `frontend/`.

```bash
npm ci                                   # install
npm start                                # dev server on http://localhost:4200
npm test -- --no-watch                   # unit tests (Vitest)
npm run build                            # production build in dist/
npx playwright install chromium          # once, before the first browser test
npm run e2e                              # browser test (Playwright)
npx ng generate component <name>         # new component
```

The dev server forwards `/api` and `/health` to the .NET API on port 5080 ([proxy.conf.json](proxy.conf.json)).
