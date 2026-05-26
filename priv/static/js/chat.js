/* 
==========================================================
  ChatLink — Messaging System
  Version: 10-31-2025

  Description:
    Frontend script for the ChatLink real-time chat platform.
    Works alongside the Elixir (Phoenix) backend to manage
    user authentication, WebSocket connections, and message
    persistence through Supabase.

  Features:
    • Live chat updates via Elixir WebSocket server
    • Supabase-based user authentication and storage
    • Automatic message syncing and persistence
    • XSS-safe rendering and responsive chat UI

  Stack:
    - Frontend: JavaScript (ES Modules)
    - Backend: Elixir / Phoenix Framework
    - Database & Auth: Supabase
==========================================================
*/



import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm"; // Import Supabase client library

// --- Supabase Configuration ---
const SUPABASE_URL = "https://ictowrugbeoxhqfycxps.supabase.co"; // Your Supabase project URL
const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImljdG93cnVnYmVveGhxZnljeHBzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2MTg2OTkwNywiZXhwIjoyMDc3NDQ1OTA3fQ.ac7-ABmp1hRlX-CB5XgWsf2Aobujm1uWDZ1hcRVexF4"; // Public (anon) Supabase key
const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY); // Create Supabase client instance

// --- DOM Elements ---
const messagesUl = document.getElementById("messages"); // List container for chat messages
const messagesContainer = document.getElementById("messages-container"); // Scrollable chat area
const sendForm = document.getElementById("sendForm"); // Message send form
const textInput = document.getElementById("text"); // Text input field
const popup = document.getElementById("popupAuth"); // Popup notification element
const signoutBtn = document.getElementById("signout"); // Sign-out button

// --- State Variables ---
let socket = null; // Holds the WebSocket connection
let currentUser = null; // Current Supabase user object
let displayName = null; // User’s display name or email
let lastMessageDay = null; // Tracks date to insert separators
const pendingMessages = new Set(); // Track sent messages to avoid duplicates


// --- Popup Helper Function ---
function showPopup(message, type = "info") {
  popup.textContent = message; // Set popup text
  popup.className = "popupAuth"; // Reset CSS classes
  void popup.offsetWidth; // Force reflow (restart CSS animation)
  popup.classList.add("show", type); // Add CSS animation + style
  setTimeout(() => popup.classList.remove("show"), 3000); // Hide after 3 seconds
}

// --- Initialize Chat ---
(async function init() {
  const { data } = await supabase.auth.getSession(); // Get active session from Supabase
  const session = data?.session; // Extract session safely

  if (!session || !session.user) { // If not logged in...
    window.location.href = "index.html"; // Redirect to login page
    return;
  }

  currentUser = session.user; // Store user info
  displayName = currentUser.user_metadata?.display_name || currentUser.email; // Prefer custom name or fallback to email

  showPopup(`Welcome, ${displayName}!`); // Greet the user
  await loadMessageHistory(); // Load past messages from Supabase
  startWebSocket(); // Connect to WebSocket server
})();

// --- Load Chat History from Supabase ---
async function loadMessageHistory() {
  try {
    const { data, error } = await supabase
      .from("messages") // Access "messages" table
      .select("*") // Get all columns
      .order("created_at", { ascending: true }) // Sort oldest to newest
      .limit(50); // Limit to 50 messages

    if (error) throw error; // Throw if query fails

    messagesUl.innerHTML = ""; // Clear old messages
    lastMessageDay = null; // Reset date tracking

    data.forEach((m) => appendMessage(m.user_name, m.text, m.created_at)); // Render each message
  } catch (err) {
    console.error("History load error:", err); // Log error
    showPopup("Failed to load messages.", "error"); // Show popup error
  }
}

// --- WebSocket Setup ---
function startWebSocket() {
  const protocol = window.location.protocol === "https:" ? "wss" : "ws"; // Choose protocol based on whether the page is https or http
  socket = new WebSocket(`${protocol}://${window.location.host}/ws`); // Create a WebSocket connection to your backend

  // Called when the WebSocket connection successfully opens
  socket.onopen = () => {
    console.log("WebSocket connected.");

    try {
      // Retrieve the last join timestamp from local storage
      const lastJoin = localStorage.getItem("lastJoinTime");
      const now = Date.now();

      // Send a join message only if the last join was >5 minutes ago
      if (!lastJoin || isNaN(Number(lastJoin)) || now - Number(lastJoin) > 300000) {
        const joinText = `${displayName} joined the chat!`;
        
        // Send a "join" type message through WebSocket
        socket.send(JSON.stringify({ type: "join", user: displayName, text: joinText }));
        
        // Save the current time as the last join timestamp
        localStorage.setItem("lastJoinTime", now.toString());

        // Show the join message immediately for the joiner
        appendMessage(displayName, joinText, new Date().toISOString());
      }
    } catch (err) {
      // Fallback in case of error retrieving last join time
      console.error("Error checking last join time:", err);
      const joinText = `${displayName} joined the chat!`;
      socket.send(JSON.stringify({ type: "join", user: displayName, text: joinText }));
      localStorage.setItem("lastJoinTime", Date.now().toString());
      appendMessage(displayName, joinText, new Date().toISOString());
    }
  };

  // Called whenever a message is received from the WebSocket server
  socket.onmessage = (event) => {
    try {
      const data = JSON.parse(event.data); // Parse the JSON payload

      // --- Handle chat history sent on connection ---
      if (data.type === "history" && Array.isArray(data.messages)) {
        messagesUl.innerHTML = ""; // Clear previous messages
        lastMessageDay = null; // Reset day tracking for separators
        // Render each historical message
        data.messages.forEach((m) => appendMessage(m.user_name, m.text, m.created_at));
      }

      // --- Handle normal chat messages ---
      if (data.type === "message" && data.message) {
        // Show messages from others OR join messages
        if (data.message.user_name !== displayName || data.message.text.endsWith("joined the chat!")) {
          appendMessage(
            data.message.user_name, 
            data.message.text, 
            data.message.created_at || new Date().toISOString()
          );
        }
      }

      // --- Handle join messages explicitly ---
      if (data.type === "join" && data.user && data.text) {
        // Always append the join message for receivers
        appendMessage(data.user, data.text, new Date().toISOString());
      }

    } catch (e) {
      console.error("WS message error:", e); // Log errors if parsing fails
    }
  };

  // Called when the WebSocket closes
  socket.onclose = () => {
    console.warn("WebSocket closed — reconnecting...");
    setTimeout(startWebSocket, 2000); // Try to reconnect after 2 seconds
  };

  // Called when a WebSocket error occurs
  socket.onerror = (err) => console.error("WebSocket error:", err);
}


// --- Send Message Event ---
sendForm.addEventListener("submit", async (e) => {
  e.preventDefault(); // Prevent the default form submission (page reload)

  const text = textInput.value.trim(); // Get the input text and remove extra whitespace
  if (!text) return; // Do nothing if the input is empty

  const tempId = crypto.randomUUID(); // Generate a unique temporary ID for this message
  const message = {
    user_name: displayName, // Current user's display name
    text, // The message content
    created_at: new Date().toISOString(), // Timestamp for the message
    temp_id: tempId // Attach temp ID for tracking duplicates
  };

  // 1. Optimistically show message locally
  appendMessage(displayName, text, message.created_at, tempId);
  pendingMessages.add(tempId);

  // 2. Send via WebSocket
  if (socket && socket.readyState === WebSocket.OPEN) {
    socket.send(JSON.stringify({ user: displayName, text, temp_id: tempId }));
  }

  textInput.value = ""; // Clear the input field for the next message
});


// --- Sign Out ---
signoutBtn?.addEventListener("click", async () => {
  await supabase.auth.signOut(); // Log out user from Supabase
  window.location.href = "index.html"; // Redirect to login
});

// --- Append Message with Date Separator ---
function appendMessage(user, text, ts, tempId = null) {
  const messageDate = ts ? new Date(ts) : new Date();
  const messageDay = messageDate.toDateString();

  if (lastMessageDay !== messageDay) {
    lastMessageDay = messageDay;
    const dateLi = document.createElement("li");
    dateLi.className = "date-separator";
    dateLi.dataset.date = messageDay;
    dateLi.textContent = formatDateForDisplay(messageDate);
    messagesUl.appendChild(dateLi);
  }

  // Prevent duplicates
  if (tempId && pendingMessages.has(tempId)) {
    pendingMessages.delete(tempId); // remove from pending
  }

  const li = document.createElement("li");
  if (user === displayName) li.classList.add("me");

  const time = messageDate.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  li.innerHTML = `<strong>${escapeHtml(user)}</strong>
                  <span class="time">${time}</span>
                  <div>${escapeHtml(text)}</div>`;
  messagesUl.appendChild(li);
  messagesContainer.scrollTop = messagesContainer.scrollHeight;
}

// --- Format Date for Display ---
function formatDateForDisplay(date) {
  const today = new Date().toDateString(); // Today’s date
  const yesterday = new Date(); // Yesterday’s date
  yesterday.setDate(yesterday.getDate() - 1);

  if (date.toDateString() === today) return "Today"; // Show “Today”
  if (date.toDateString() === yesterday.toDateString()) return "Yesterday"; // Show “Yesterday”
  return date.toLocaleDateString(); // Else show formatted date
}

// --- Escape HTML to Prevent XSS ---
function escapeHtml(str) {
  return String(str)
    .replace(/&/g, "&amp;") // Replace &
    .replace(/</g, "&lt;") // Replace <
    .replace(/>/g, "&gt;") // Replace >
    .replace(/"/g, "&quot;") // Replace "
    .replace(/'/g, "&#39;"); // Replace '
}