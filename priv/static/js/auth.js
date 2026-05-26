/* 
==========================================================
  ChatLink — Authentication Script
  Version: 10-31-2025

  Description:
    This script handles all user authentication for ChatLink.
    It manages sign-in and sign-up flows using Supabase Auth,
    provides real-time feedback via popup notifications, 
    and redirects users to the chat interface upon success.

  Technologies:
    - Supabase JavaScript Client v2
    - Vanilla JavaScript (ES Modules)
    - HTML5 + CSS3 Integration

  Files Used With:
    - index.html (Login Page)
    - signup.html (Sign-Up Page)
==========================================================
*/


import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// ------------------------------------------------------------
// Supabase Configuration
// ------------------------------------------------------------
const SUPABASE_URL = "https://ictowrugbeoxhqfycxps.supabase.co"; // Your Supabase project URL
const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImljdG93cnVnYmVveGhxZnljeHBzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2MTg2OTkwNywiZXhwIjoyMDc3NDQ1OTA3fQ.ac7-ABmp1hRlX-CB5XgWsf2Aobujm1uWDZ1hcRVexF4"; // Public anon key (safe for frontend)
const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY); // Initialize Supabase client

// ------------------------------------------------------------
// Popup Notification Helper
// Displays small messages on the screen (success, error, etc.)
// ------------------------------------------------------------
function showPopupAuth(message, type = "info") {
  const popup = document.getElementById("popupAuth"); 
  if (!popup) return; // Exit if no popup element found

  popup.textContent = message;
  popup.className = "popupAuth"; // Reset classes
  void popup.offsetWidth; // Force reflow to restart animation
  popup.classList.add("show", type); // Add visible + type class
  setTimeout(() => popup.classList.remove("show"), 3000); // Hide after 3 seconds
}

// ------------------------------------------------------------
// Sign In Logic
// Handles user login using Supabase Auth
// ------------------------------------------------------------
const loginForm = document.getElementById("loginForm");
if (loginForm) {
  loginForm.addEventListener("submit", async (e) => {
    e.preventDefault(); // Prevent page reload

    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value.trim();

    try {
      // Attempt to log in with email + password
      const { data, error } = await supabase.auth.signInWithPassword({ 
        email, 
        password 
      });

      if (error) throw error; // Handle auth errors

      showPopupAuth("Welcome back!");
      // Redirect to chat page after short delay
      setTimeout(() => (window.location.href = "/chat.html"), 1000);
    } catch (err) {
      console.error("Sign-in error:", err);
      showPopupAuth(err.message, "error");
    }
  });
}

// ------------------------------------------------------------
// Sign Up Logic
// Handles user registration using Supabase Auth
// ------------------------------------------------------------
const signupForm = document.getElementById("signupForm");
if (signupForm) {
  signupForm.addEventListener("submit", async (e) => {
    e.preventDefault(); // Prevent reload

    const name = document.getElementById("name").value.trim();
    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value.trim();

    try {
      // Attempt to register new user
      const { data, error } = await supabase.auth.signUp({
        email,
        password,
        options: { data: { display_name: name } },
      });

      if (error) throw error;
      
      showPopupAuth("Account created!");
      // Redirect to chat after signup
      setTimeout(() => (window.location.href = "chat.html"), 1000);
    } catch (err) {
      console.error("Sign-up error:", err);
      showPopupAuth(err.message, "error");
    }
  });
}
