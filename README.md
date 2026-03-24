# AI-Powered Job Application Tracker

A dynamic **Job Application Tracker** built with **Django + Django REST Framework + Bootstrap + Selenium/Requests scraping**.

This project helps users:
- track job applications
- manually add jobs
- update application status
- delete jobs
- filter and search jobs
- scrape real job listings
- view dashboard statistics

---

## Features

### Core Features
- Add job applications manually
- View all saved jobs in a dashboard
- Update job status
- Delete jobs
- Search jobs by title, company, location, or tags
- Filter jobs by status
- Filter jobs by source
- Paginated job list
- Dashboard cards for:
  - Total Jobs
  - Applied Jobs
  - Interviews
  - Rejected Jobs

### Scraper Features
- **RemoteOK scraper** using `requests`
- **TimesJobs scraper** using `selenium`

### API Features
Built using Django REST Framework:
- `GET /api/jobs/`
- `POST /api/jobs/`
- `PATCH /api/jobs/<id>/`
- `DELETE /api/jobs/<id>/`
- `POST /api/jobs/scrape/`
- `GET /api/jobs/stats/`

---

## Tech Stack

- **Python**
- **Django**
- **Django REST Framework**
- **Bootstrap 5**
- **JavaScript**
- **SQLite**
- **Requests**
- **Selenium**
- **webdriver-manager**
- **python-decouple**

---

## Project Structure

```bash
job_tracker/
│
├── job_tracker/        # Main project settings
├── jobs/               # Main app
│   ├── models.py
│   ├── views.py
│   ├── serializers.py
│   ├── scraper.py
│   ├── urls.py
│   └── migrations/
│
├── templates/
│   └── dashboard.html
│
├── static/
├── db.sqlite3
├── manage.py
├── requirements.txt
└── .env.example


# The TimesJobs scraper may crash on some systems due to:
Chrome / ChromeDriver version mismatch
Selenium environment issues
Headless browser compatibility issues on Windows
Website structure changes
In my local setup:
RemoteOK scraper works correctly
TimesJobs scraper may raise Selenium/ChromeDriver errors
This is a known local compatibility issue, not a complete project failure.
Because of this:
RemoteOK is the recommended scraper for demo/testing
TimesJobs is included as an experimental/local scraper


### HOW TO RUN
"""`Bash
git clone
https://github.com/Shubham-Dev00/job-tracker
cd job tracker

python -m venv venv
venv\Scripts\activate

pip install -r requirements.txt
create .env file in the root folder and add
SECRET_KEY=your-secret-key
DEBUG=TRUE
ALLOWED_HOST=127.0.0.1,localhost

`Bash
python manage.py makemigrations
python manage.py migrate
python manage.py runserver