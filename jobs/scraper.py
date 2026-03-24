import time
import logging
import requests
import re

logger = logging.getLogger(__name__)

REMOTEOK_API = 'https://remoteok.com/api'

def scrape_remoteok(keyword='python', max_jobs=30):
    headers = {
        'User-Agent': 'Mozilla/5.0 (compatible; JobTracker/1.0)',
        'Accept': 'application/json',
    }
    try:
        response = requests.get(f'{REMOTEOK_API}?tag={keyword}', headers=headers, timeout=15)
        response.raise_for_status()
    except requests.RequestException as exc:
        logger.error('RemoteOK request failed: %s', exc)
        raise

    data = response.json()
    jobs_raw = [item for item in data if isinstance(item, dict) and 'position' in item]
    results = []
    for item in jobs_raw[:max_jobs]:
        tags = item.get('tags', [])
        tags_str = ', '.join(tags) if isinstance(tags, list) else str(tags)
        results.append({
            'title':       item.get('position', '').strip(),
            'company':     item.get('company', '').strip(),
            'location':    item.get('location', 'Remote').strip() or 'Remote',
            'url':         item.get('url', '').strip(),
            'salary':      _format_salary(item.get('salary_min'), item.get('salary_max')),
            'description': _strip_html(item.get('description', '')),
            'tags':        tags_str,
        })
    logger.info('RemoteOK: fetched %d jobs for "%s"', len(results), keyword)
    return results


def _format_salary(salary_min, salary_max):
    if salary_min and salary_max:
        return f'${int(salary_min):,} - ${int(salary_max):,} / year'
    if salary_min:
        return f'From ${int(salary_min):,} / year'
    if salary_max:
        return f'Up to ${int(salary_max):,} / year'
    return ''


def _strip_html(text):
    clean = re.compile(r'<[^>]+>')
    return clean.sub('', text).strip()[:2000]


def scrape_timesjobs(keyword='python', location='', max_jobs=20):
    from selenium import webdriver
    from selenium.webdriver.common.by import By
    from selenium.webdriver.chrome.options import Options
    from selenium.webdriver.chrome.service import Service
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    from webdriver_manager.chrome import ChromeDriverManager

    options = Options()
    options.add_argument('--headless')
    options.add_argument('--no-sandbox')
    options.add_argument('--disable-dev-shm-usage')
    options.add_argument('--disable-gpu')
    options.add_argument('--window-size=1920,1080')
    options.add_argument('user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36')
    options.add_experimental_option('excludeSwitches', ['enable-automation'])
    options.add_experimental_option('useAutomationExtension', False)

    service = Service(ChromeDriverManager().install())
    driver  = webdriver.Chrome(service=service, options=options)
    results = []

    try:
        url = (
            'https://www.timesjobs.com/candidate/job-search.html'
            '?searchType=personalizedSearch&from=submit'
            f'&txtKeywords={keyword}&txtLocation={location}'
        )
        driver.get(url)
        WebDriverWait(driver, 15).until(
            EC.presence_of_element_located((By.CSS_SELECTOR, 'li.clearfix.job-bx'))
        )
        time.sleep(2)

        for card in driver.find_elements(By.CSS_SELECTOR, 'li.clearfix.job-bx')[:max_jobs]:
            try:
                results.append({
                    'title':       _safe_text(card, By.CSS_SELECTOR, 'h2 a'),
                    'company':     _safe_text(card, By.CLASS_NAME, 'joblist-comp-name').replace('\n', ' ').strip(),
                    'location':    _safe_text(card, By.CSS_SELECTOR, 'ul.top-jd-dtl li:nth-child(2)') or location or 'India',
                    'url':         card.find_element(By.CSS_SELECTOR, 'h2 a').get_attribute('href') or '',
                    'salary':      _safe_text(card, By.CSS_SELECTOR, 'ul.top-jd-dtl li:nth-child(1)'),
                    'description': _safe_text(card, By.CLASS_NAME, 'list-job-dtl'),
                    'tags':        _safe_text(card, By.CSS_SELECTOR, 'ul.tags li'),
                })
            except Exception:
                continue
    finally:
        driver.quit()

    return results


def _safe_text(parent, by, selector):
    try:
        return parent.find_element(by, selector).text.strip()
    except Exception:
        return ''
