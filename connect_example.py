"""
Selenium ko already-open debug Chrome (port 9222) se connect karne ka example.

Pehle '1-Click-Launch.bat' chalao (Chrome debug mode me khul jayega, Gmail logged-in).
Fir yeh script chalao -- yeh usi Chrome ko control karega, naya window nahi kholega.
"""

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By


def get_debug_driver(port: int = 9222) -> webdriver.Chrome:
    """Already running debug Chrome se connect karta hai."""
    options = Options()
    options.add_experimental_option("debuggerAddress", f"127.0.0.1:{port}")
    # Selenium Manager (Selenium 4.6+) khud sahi chromedriver le aata hai.
    driver = webdriver.Chrome(options=options)
    return driver


if __name__ == "__main__":
    driver = get_debug_driver()

    # Example: pehle se logged-in Google account par ho
    driver.get("https://www.google.com")
    print("Connected! Current title:", driver.title)

    # ---- yaha se apni automation likho ----
    # e.g. driver.find_element(By.XPATH, "...").click()

    # NOTE: driver.quit() mat karo agar Chrome ko open rakhna hai.
    # Sirf connection chhodna hai to kuch mat karo, ya browser band karna ho to quit().
