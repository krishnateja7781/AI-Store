# 🛒 AI-Store

An AI store bot built with **n8n**: customers order items in plain language (on **Telegram** or in n8n's chat), and the AI checks stock in **Google Sheets**, calculates the bill and saves the order.

![order items](https://github.com/user-attachments/assets/31332845-2b74-45c6-be62-08859cb597d8)

## How it works

```
Telegram / Chat  →  AI Store Agent  →  reply to the customer
                        │
        ┌───────────────┼────────────────┐
  check_inventory   calculate_bill    save_order
  (Google Sheets)   (JavaScript)      (Google Sheets)
```

The agent handles three cases:

| Case | What happens |
|---|---|
| ✅ **All items available** | Confirms the order, shows the bill and total, gives delivery details, saves it to the **Orders** sheet |
| ❌ **No items available** | Tells the customer the order can't be taken and suggests items in stock |
| ⚖️ **Some items available** | Lists what's available and asks: continue with those, or cancel? Then confirms or cancels |

The agent remembers the conversation per chat (last 12 messages), so it understands a reply like "yes, continue".

### Example

> **Customer:** Hi, I want 2 Milk and 1 Bread
> **Bot:** ✅ Order confirmed!
> Milk (1L) x2 @ ₹30 = ₹60
> Bread x1 @ ₹40 = ₹40
> TOTAL: ₹100
> Delivery within 2-3 business days, cash on delivery.

## Files

| File | What it is |
|---|---|
| `AI-Store-workflow.json` | The n8n workflow. Import it into n8n |
| `inventory-sample.csv` | Sample stock list (Item, Price, Stock) |
| `start-ai-store.ps1` | Starts ngrok and n8n together so Telegram works from your own PC |

## Setup

### 1. Install n8n
You need [Node.js](https://nodejs.org) 20 or newer. Then run:
```bash
npx n8n
```
Open http://localhost:5678 and create your account. (Or use [n8n Cloud](https://n8n.io/cloud/).)

### 2. Import the workflow
In n8n: **Create workflow** → **⋯** menu → **Import from file** → choose `AI-Store-workflow.json`.

### 3. Add your credentials
Open each node with a red warning and create a credential:

| Credential | Where to get it |
|---|---|
| **Groq** (the AI model) | Free API key at https://console.groq.com/keys |
| **Google Sheets** | Sign in with Google (OAuth2). See [n8n's guide](https://docs.n8n.io/integrations/builtin/credentials/google/) |
| **Telegram** | Create a bot with [@BotFather](https://t.me/BotFather) and copy its token |

### 4. Create the store sheet (one time)
Under **⚙️ One-time setup**, click **Execute workflow**. This creates a Google Sheet called **AI Store** with sample **Inventory** and an empty **Orders** tab.

Copy the new sheet's ID from its URL (`docs.google.com/spreadsheets/d/`**`THIS_PART`**`/edit`). Paste it into the **Document** field of the `check_inventory` and `save_order` tools.

To use your own products, just edit the **Inventory** tab.

### 5. Try it
Click **Open chat** at the bottom of the editor and type an order, e.g. `I want 3 Apple and 1 Sugar`.

### 6. Go live on Telegram
Click **Publish** to activate the workflow. Telegram needs a public **HTTPS** address to reach n8n, so:
- **n8n Cloud** or a hosted server (Render, Railway, a VPS…): works directly.
- **Your own PC (Windows)**: use [ngrok](https://ngrok.com). Install it, then add your token once with `ngrok config add-authtoken <your-token>`. After that, run the included script:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\start-ai-store.ps1
  ```
  It starts an ngrok tunnel and then starts n8n with that public address. Keep the window open while the bot should work.
  The address changes on every restart, and the script handles this. For a fixed address, claim a free domain at https://dashboard.ngrok.com/domains and run the script with `-Domain your-name.ngrok-free.app`.

Then message your bot on Telegram.

## Ideas to extend
- Reduce **Stock** in the sheet after each confirmed order
- Ask for the delivery address and phone number
- Send the bill as a PDF
- Add payment links

## Built with
n8n · Groq (`openai/gpt-oss-120b`) · Google Sheets · Telegram
