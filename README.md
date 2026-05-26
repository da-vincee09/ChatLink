```markdown
# ChatLink

**ChatLink** is a real-time messaging web application built with **Elixir**, **Supabase**, and **Vanilla JavaScript**.  
It provides instant, secure communication with a lightweight architecture powered by Elixir’s concurrency and reliability.

## Overview

ChatLink enables users to:
- Log in securely via Supabase authentication  
- Send and receive messages instantly using WebSockets  
- Experience seamless message persistence and live updates  

The system is designed for scalability, reliability, and simplicity — ideal for demonstrating real-time app design using Elixir’s OTP and PubSub.

## Tech Stack

**Backend:** Elixir (Plug, Cowboy, GenServer, OTP, Registry)  
**Database & Auth:** Supabase  
**Frontend:** HTML, CSS, and Vanilla JavaScript  

## Architecture

[ Browser ] ⇄ [ Elixir Backend ] ⇄ [ Supabase ]
↑              ↓
(REST / WebSocket)


**Flow:**
1. User logs in through Supabase → receives JWT token  
2. Backend verifies the token via `ChatLink.Auth`  
3. WebSocket connects via `ChatLink.ChatSocket`  
4. Messages are handled by `ChatLink.ChatServer`  
5. Broadcast to all clients using `ChatLink.PubSub`  
6. Frontend updates live without page reload  

---

## Features

- Secure user authentication (JWT)
- Real-time chat updates via WebSocket
- Persistent message storage in Supabase
- Auto-reconnect and live sync
- OTP supervision for crash recovery
- Responsive and mobile-friendly UI

## Installation

### 1. Prerequisites
- [Elixir](https://elixir-lang.org/install.html)
- [Supabase](https://supabase.com/) project with API keys

### 2. Environment Variables
Create a `.env` file in your project root:
```bash
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_KEY=your-service-key
PORT=4000
````

### 3. Install Dependencies

```bash
mix deps.get
```

### 4. Run the App

```bash
mix run --no-halt
```

Visit: [http://localhost:4000](http://localhost:4000)

## Frontend

Frontend files are served from `priv/static/`.

Includes:

* `index.html` — main chat interface
* `style.css` — responsive styling with CSS variables
* `app.js` — handles auth, WebSocket, and message rendering

## Security

* JWT tokens verified on the backend
* Escaped message content to prevent XSS
* OTP supervision tree restarts crashed processes
* Logged and isolated error handling

## Key Modules

| Module                 | Function                             |
| ---------------------- | ------------------------------------ |
| `ChatLink.Application` | Entry point, starts supervision tree |
| `ChatLink.ChatServer`  | Handles messages and broadcasts      |
| `ChatLink.Auth`        | Verifies Supabase JWT tokens         |
| `ChatLink.ChatSocket`  | Manages WebSocket connections        |
| `ChatLink.PubSub`      | Handles message broadcasting         |
| `ChatLink.Router`      | Routes HTTP and WebSocket requests   |
| `ChatLink.Config`      | Loads environment variables          |


## Future Enhancements

* User presence tracking
* Group & private chat rooms
* Emoji & media support
* File sharing
* Push notifications

## 👥 Team

| Name                     | Role                       |
| ------------------------ | -------------------------- |
| **Eric Jerwin Asuncion** | Backend & Architecture     |
| **Sean Martin Galleto**  | Frontend & UI              |
| **Rodini Vince Rosario** | Integration & Design       |
| **Jhay-ahr Tindoc**      | Authentication & WebSocket |


## License

MIT License © 2025 ChatLink Team

**ChatLink** — Lightweight. Scalable. Real-time.


