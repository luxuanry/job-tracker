# Job Tracker

**English** | [Français](README.fr.md)

A full-stack web app to follow job applications from the first "I'd like to apply" to the offer.

I built it to organise my own internship search as a student at École 42 Paris, and I use it throughout my search.

![Overview dashboard with demo data](docs/screenshot.png)

## Features

- **Overview dashboard**: key numbers (total, active, interviews, offers), weekly activity chart, a "needs attention" list and the most recent applications
- **Applications**: table or card view, full-text search, filters by status and date, sorting
- **Pipeline**: Kanban board with drag and drop across seven stages (Wishlist, Applied, Replied, Interview, Offer, No response, Rejected)
- **Analytics**: response, interview and offer rates, applications per month, breakdown by status, contract type and location
- **Detail drawer**: change the status, rate your interest, open the job link, attach or remove the CV sent for this application
- **One CV per application** (PDF, DOC, DOCX), so I always know which version I sent
- **Three languages**: English, French and Chinese, switchable in one click (choice remembered, browser language used by default)
- **Responsive**: the sidebar becomes a top bar on small screens and lists switch to cards on phones

| Pipeline | Analytics |
|----------|-----------|
| ![Kanban pipeline](docs/pipeline.png) | ![Analytics page](docs/analytics.png) |

## Tech stack

| Layer | Choice |
|-------|--------|
| Backend | Python, FastAPI, Pydantic for validation |
| Database | SQLite with plain SQL (parameterised queries, CHECK constraints, foreign keys) |
| Frontend | One HTML file: vanilla JavaScript, hash-based routing, inline SVG charts and icons, no framework and no build step |
| Design | Inter typeface, a small design system (buttons, inputs, badges, cards, drawer, modal, toasts) |
| Tests | pytest + FastAPI TestClient |

## Run it locally

```bash
git clone https://github.com/luxuanry/job-tracker.git
cd job-tracker
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app:app --reload
```

Then open http://127.0.0.1:8000. Interactive API docs: http://127.0.0.1:8000/docs

On macOS you can also double-click `start.command`: it stops an old Job Tracker server still holding port 8000 (or picks the next free port), starts the app and opens the browser.

### Try it with demo data

All companies in the demo are fictional.

```bash
JOB_TRACKER_DB=demo.db python seed_demo.py
JOB_TRACKER_DB=demo.db uvicorn app:app --reload
```

### Run the tests

```bash
pip install -r requirements-dev.txt
pytest
```

## API

| Method | Path | Description |
|--------|------|-------------|
| GET | /api/statuses | Allowed status values |
| GET | /api/stats | Counts per status and response rate |
| GET | /api/applications | List (optional `?status=` and `&search=`) |
| POST | /api/applications | Create an application |
| PATCH | /api/applications/{id} | Update some fields (used by drag and drop) |
| DELETE | /api/applications/{id} | Delete an application |
| GET | /api/cvs | List uploaded CVs |
| POST | /api/cvs | Upload a CV (multipart, field `file`, max 10 MB) |
| GET | /api/cvs/{id}/file | Open or download a CV |

## Project structure

```
app.py            HTTP layer: routes and validation with Pydantic
db.py             Database access only (all SQL lives here)
seed_demo.py      Fills a separate database with fictional applications
static/index.html The single-page front end
start.command     macOS launcher (double-click to start)
docs/             Screenshots
tests/            API and migration tests
```

## Design notes

- **Separation of layers**: `db.py` knows nothing about HTTP, `app.py` knows nothing about SQL.
- **Validation in two places**: Pydantic rejects bad input with a 422 before it reaches the database, and SQLite CHECK constraints guard the data itself.
- **Safe file uploads**: CVs are saved under random names, with an extension allow-list and a size limit; the original file name is kept only for display.
- **Light i18n**: static labels carry a `data-i18n` key and dynamic text goes through a `t()` function, so adding a language means adding one dictionary. Dates follow the selected language.
- **Responsive feedback**: moving a card updates the board immediately, then syncs with the API; errors and confirmations appear as small toasts.
- **Accessibility**: keyboard navigation (Enter opens an item, Escape closes panels), visible focus rings, and reduced motion respected.
- **Privacy**: the real database and uploaded CVs are listed in `.gitignore` and never committed. Screenshots use the fictional demo data.

## How I built it

I developed this project with an AI coding assistant. My part was to write precise specs (features, layout, design system), review every change, test the app against the real API and fix what did not match. It is also how I like to work: spend time on what the product should do, and stay in control of the result.
