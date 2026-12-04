# Daily News Agent

A Python agent that reads several news feeds every morning and emails you a short summary of the most important stories. It is made for people who want a quick daily briefing on tech, economy, markets and Asia, without opening many websites.

## How it works

1. **Sources.** The agent reads 5 RSS feeds (TechCrunch, BBC Business, CNBC, TechNode and CNA).
2. **Filter.** It keeps only the stories published in the last 24 hours. It sends Claude at most 30 stories per source.
3. **Selection.** One call to the Claude API picks the most important stories of each section, using the criteria written in the prompt. It avoids repeated stories across sources.
4. **Email.** The report is converted to simple HTML and sent with the Resend API to your email.
5. **Schedule.** On macOS, a `launchd` job runs the agent every day at 8:00 a.m.

## Main features

- 4 sections, up to 5 bullets each (maximum 20 stories):
  - Tech and startups (TechCrunch)
  - World economy (BBC Business)
  - Stock market (CNBC)
  - Asia and tech in China (TechNode + CNA, 5 bullets in total)
- Each bullet has a short summary, the reason it was chosen (in parentheses) and the link.
- No repeated stories: if two sources cover the same news, only one bullet is kept and the other source is mentioned.
- If fewer stories meet the criteria, the agent shows fewer bullets. It does not add filler.
- Output language: Spanish (the prompt and the email are written in Spanish).
- Test modes: `--solo-leer` and `--sin-correo`.
- Clear errors if a key is missing, a feed fails, or the answer is cut off.
- Secrets are kept in `.env`, never in the code.

## Technologies

- Python 3
- [feedparser](https://pypi.org/project/feedparser/) to read RSS feeds
- [anthropic](https://pypi.org/project/anthropic/) SDK, with the model `claude-haiku-5-5`
- [python-dotenv](https://pypi.org/project/python-dotenv/) to load `.env`
- [httpx](https://pypi.org/project/httpx/) to call the Resend API
- [Resend](https://resend.com) to send the email
- macOS `launchd` (and optionally `pmset`) to schedule it

## Prerequisites

- Python 3 (developed and tested with Python 3.9.6 on macOS).
- An [Anthropic API key](https://console.anthropic.com) with credit.
- A [Resend](https://resend.com) account and API key.
- macOS, if you want to use the included `launchd` schedule. The Python script itself has no macOS-only code, but other systems need their own scheduler.

## Installation and setup

```bash
# 1. Go to the project folder
cd Agente_Noticias

# 2. Create and activate a virtual environment
python3 -m venv .venv
source .venv/bin/activate

# 3. Install the dependencies
pip install -r requirements.txt

# 4. Create your .env file from the example
cp .env.example .env
```

Then open `.env` and replace the fake values with your real keys (no quotes).

## Environment variables

| Variable | What it is |
|---|---|
| `ANTHROPIC_API_KEY` | Your Claude API key |
| `RESEND_API_KEY` | Your Resend API key |
| `EMAIL_DESTINO` | The email that receives the news |

Notes:

- The sender is fixed in the code as `Agente Noticias <onboarding@resend.dev>`.
- With that test sender, Resend only delivers to the email registered in your Resend account. To send to other addresses or use your own sender, you need a verified domain in Resend.

## Usage

Run it from the project folder with the virtual environment active:

```bash
# Read the feeds only (no Claude, no email, no cost)
python agente.py --solo-leer

# Build the report with Claude but do NOT send the email
python agente.py --sin-correo

# Full run: build the report and send the email
python agente.py
```

### Run it every day (macOS)

The project includes `ejecutar.sh` and `local.agente-noticias.plist`. Both contain absolute paths (`/Users/shere/agentes/Agente_Noticias`). Edit them to match your own folder first.

```bash
# Make the script executable
chmod +x ejecutar.sh

# Install and start the daily job (8:00 a.m.)
cp local.agente-noticias.plist ~/Library/LaunchAgents/
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.agente-noticias.plist

# Check that it is loaded
launchctl print gui/$(id -u)/local.agente-noticias

# Run it right now to test the job
launchctl kickstart gui/$(id -u)/local.agente-noticias

# Stop the daily emails
launchctl bootout gui/$(id -u)/local.agente-noticias
```

What happens if the Mac is not available at 8:00:

- **Asleep:** the job runs when the Mac wakes up.
- **Powered off:** that day is skipped.

Optional: wake the Mac at 7:59 every day.

```bash
sudo pmset repeat wakeorpoweron MTWRFSU 07:59:00
```

Output and errors are saved in `agente.log` and `launchd_error.log`.

## Example output

Fictional data:

```text
## Tecnología y startups

• Acme AI recauda 500 millones de dólares y duplica su valoración. (Gran ronda de financiamiento; también lo cubrió CNBC)
https://example.com/acme-ai-raises-500m

• Una gran red social exigirá etiquetar las imágenes creadas con IA. (Cambio que afecta a muchos usuarios)
https://example.com/social-network-ai-labels

## Economía mundial

• El banco central de un país europeo mantiene sus tasas de interés sin cambios. (Decisión de banco central)
https://example.com/central-bank-holds-rates

## Bolsa y mercados

• Las acciones de una gran tecnológica caen 8% tras dar una guía débil. (Resultados que mueven la acción)
https://example.com/tech-stock-falls

## Asia y tecnología en China

• Una empresa china lanza un nuevo modelo de IA con soporte para chips locales. (Lanzamiento de modelo de IA)
https://example.com/china-ai-model-launch
```

The email subject looks like: `Tus noticias de hoy: tecnología, economía, mercados y Asia (dd/mm/yyyy)`.

## Project structure

```text
Agente_Noticias/
├── agente.py                    # Main program: reads feeds, asks Claude, sends the email
├── ejecutar.sh                  # Script that the daily job runs
├── local.agente-noticias.plist  # macOS launchd job (8:00 a.m. every day)
├── requirements.txt             # Python dependencies (pinned versions)
├── .env.example                 # Example of the environment variables (fake values)
├── .gitignore                   # Files that must not be uploaded to GitHub
├── NOTAS.txt                    # Personal notes and commands (in Spanish)
├── .env                         # Your real keys (NOT uploaded to GitHub)
├── agente.log                   # Run log (created automatically, not uploaded)
└── launchd_error.log            # launchd errors (created automatically, not uploaded)
```

## Future improvements

Ideas, not implemented yet:

- Send the email from your own domain instead of `onboarding@resend.dev`.
- Support more languages for the report.
- Add more news sources.
- Move the sources and criteria to a configuration file.
- Add automated tests.
- Support schedulers for Linux and Windows.

## License

[COMPLETAR]
