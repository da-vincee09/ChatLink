# ============================================================
#  ChatLink — Application Configuration
#  Version: 10-31-2025
#
#  Description:
#    Defines core environment settings for the ChatLink system,
#    including Supabase integration details used for database
#    and authentication services.
# ============================================================

import Config

# Configure ChatLink application
config :chat_link,
  # Supabase project URL (your backend REST endpoint)
  supabase_url: "https://ictowrugbeoxhqfycxps.supabase.co",

  # Supabase service key (should be stored as an environment variable for security)
  supabase_key: System.get_env("SUPABASE_SERVICE_KEY")
