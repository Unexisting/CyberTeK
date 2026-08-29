# Security policy and deployment checklist

CyberTeK can intentionally create a Wi-Fi access point. An open hotspot is useful for demonstrations and initial setup, but anyone within radio range may connect. Treat it as a public local network.

## Before public or long-term deployment

- Change the IIAB administrator password immediately; never expose the admin page with its default credentials.
- Add WPA2/WPA3 protection to the hotspot unless unrestricted public access is an explicit, assessed requirement.
- Use a new, unique passphrase and share it only with intended users.
- Keep the operating system, IIAB and CyberTeK scripts updated while trusted upstream connectivity is available.
- Disable services that are not required and review listening services with `ss -tulpn`.
- Keep administrative interfaces on the local network and do not forward them to the public Internet.
- Back up configuration and locally created content separately from downloaded archives.
- Do not store confidential or personal data on a unit intended for open access.
- Confirm that distributed content is appropriately licensed and suitable for its audience.

The included hotspot helper defaults to requiring an explicit passphrase and does not embed the builder's home Wi-Fi name or credentials. The password is supplied at setup or through environment variables and is not committed to this repository.

## Reporting a vulnerability

Open a GitHub security advisory in the published repository rather than posting working credentials or exploit details in a public issue.

## Scope

Third-party vulnerabilities in Orange Pi images, IIAB, Kiwix, NetworkManager, hostapd, Ollama or downloaded content should also be reported to their maintainers. CyberTeK does not provide a security warranty.
