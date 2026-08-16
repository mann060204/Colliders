import requests

SATELLITES = [
    {'norad_id': '25544', 'name': 'ISS (ZARYA)',    'type': 'Space Station',    'operator': 'NASA/Roscosmos'},
    {'norad_id': '20580', 'name': 'NOAA-19',        'type': 'Weather Satellite','operator': 'NOAA'},
    {'norad_id': '43013', 'name': 'HST',             'type': 'Space Telescope', 'operator': 'NASA'},
    {'norad_id': '41335', 'name': 'SENTINEL-1A',    'type': 'Earth Observation','operator': 'ESA'},
    {'norad_id': '39084', 'name': 'COSMOS 2490',    'type': 'Military',         'operator': 'Roscosmos'},
    {'norad_id': '37849', 'name': 'RESOURCESAT-2',  'type': 'Remote Sensing',   'operator': 'ISRO'},
    {'norad_id': '27424', 'name': 'ENVISAT',        'type': 'Earth Observation','operator': 'ESA'},
]

try:
    existing = requests.get('http://localhost:5000/api/satellites/manage', timeout=5).json().get('count', 0)
    if existing == 0:
        added = 0
        for s in SATELLITES:
            r = requests.post('http://localhost:5000/api/satellites/manage/add', json=s, timeout=10)
            if r.status_code == 201:
                added += 1
        print(f'[Seed] Added {added} satellites to database.')
    else:
        print(f'[Seed] Already {existing} satellites in DB, skipping.')
except Exception as e:
    print(f'[Seed] Skipped: {e}')
