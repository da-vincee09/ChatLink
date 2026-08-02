# 💬 ChatLink

**ChatLink** is a real-time messaging web application built with **Elixir**, **Supabase**, and **Vanilla JavaScript**. It demonstrates secure authentication, real-time communication, and scalable backend architecture using Elixir's OTP framework and WebSockets.

---

## 📖 Overview

ChatLink enables users to communicate instantly through a lightweight and responsive messaging platform. The application combines Elixir's concurrency model with Supabase's authentication and database services to provide a fast, reliable, and secure chat experience.

---

## ✨ Features

* 🔐 Secure user authentication with Supabase JWT
* 💬 Real-time messaging using WebSockets
* ⚡ Instant message broadcasting
* 💾 Persistent message storage with Supabase
* 🔄 Automatic reconnection and live synchronization
* 🛡️ Fault-tolerant backend powered by Elixir OTP
* 📱 Responsive and mobile-friendly interface

---

## 🛠️ Tech Stack

### Backend

* 🟣 Elixir
* ⚙️ OTP
* 🔄 GenServer
* 🌐 Plug
* 🚀 Cowboy
* 📡 Registry

### Frontend

* 🌐 HTML5
* 🎨 CSS3
* ⚡ Vanilla JavaScript

### Database & Authentication

* 🟢 Supabase

---

## 🏗️ System Architecture

```text
Browser
   │
   │ HTTP / WebSocket
   ▼
Elixir Backend
   │
   ▼
Supabase
```

### Request Flow

1. 🔑 User signs in through Supabase Authentication.
2. 🛡️ A JWT access token is generated and verified by `ChatLink.Auth`.
3. 🌐 The client establishes a WebSocket connection using `ChatLink.ChatSocket`.
4. 💬 Messages are processed by `ChatLink.ChatServer`.
5. 📡 Messages are broadcast to connected clients through `ChatLink.PubSub`.
6. ⚡ The frontend updates instantly without requiring a page refresh.

---

## 📂 Project Structure

```text
ChatLink/
│
├── lib/                 # Elixir application source
├── priv/                # Static assets and configuration
├── assets/              # Frontend files
├── config/              # Application configuration
├── mix.exs              # Project dependencies
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites

Make sure you have the following installed:

* 🟣 Elixir
* 🟟 Erlang/OTP
* 🟢 A Supabase project

---

## ⚙️ Environment Variables

Create a `.env` file in the project root and configure your Supabase credentials.

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_KEY=your-service-key
PORT=4000
```

---

## ▶️ Running the Application

Install the project dependencies:

```bash
mix deps.get
```

Start the development server:

```bash
mix run --no-halt
```

Open your browser and navigate to:

```text
http://localhost:4000
```

---

## 🎯 Project Goals

This project demonstrates:

* 💬 Real-time messaging systems
* ⚡ WebSocket communication
* 🔐 JWT authentication
* 🛡️ Fault-tolerant backend development with Elixir OTP
* 🌐 Full-stack web application architecture
* 🗄️ Database integration using Supabase

---

## 📄 License

This project was developed for educational purposes to demonstrate real-time web application development using **Elixir**, **Supabase**, and **Vanilla JavaScript**.
