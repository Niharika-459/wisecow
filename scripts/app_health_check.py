
#!/usr/bin/env python3

import sys
from pathlib import Path
import time
import ssl
import urllib.request
import urllib.error


def check_application(url):
    print("=" * 45)
    print("       APPLICATION HEALTH CHECK")
    print("=" * 45)

    start_time = time.time()

    try:
        request = urllib.request.Request(
            url,
            headers={"User-Agent": "DevOps-Health-Checker"}
        )

        cert_path = Path(__file__).resolve().parent.parent / "tls" / "tls.crt"

        ssl_context = ssl.create_default_context(
        cafile=str(cert_path)

        )

        with urllib.request.urlopen(
            request,
            timeout=10,
            context=ssl_context
        ) as response:
            status_code = response.status

        response_time = (time.time() - start_time) * 1000

        print(f"URL: {url}")
        print(f"HTTP Status: {status_code}")
        print(f"Response Time: {response_time:.2f} ms")
        print("Application Status: UP")

    except (urllib.error.URLError, TimeoutError) as error:
        response_time = (time.time() - start_time) * 1000

        print(f"URL: {url}")
        print(f"Error: {error}")
        print(f"Response Time: {response_time:.2f} ms")
        print("Application Status: DOWN")
        sys.exit(1)

    print("=" * 45)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python3 app_health_check.py <URL>")
        sys.exit(1)

    check_application(sys.argv[1])