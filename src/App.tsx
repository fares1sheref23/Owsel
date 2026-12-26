import { useEffect, useState } from "react";
import { supabase } from "./lib/supabase";

function App() {
  const [status, setStatus] = useState("Connecting...");
  const [error, setError] = useState("");

  useEffect(() => {
    async function testConnection() {
      const { error } = await supabase.auth.getSession();

      if (error) {
        setStatus("Connection failed");
        setError(error.message);
      } else {
        setStatus("Connected successfully!");
      }
    }

    testConnection();
  }, []);

  return (
    <main style={{ fontFamily: "Arial", padding: "40px" }}>
      <h1>Owsal</h1>
      <h2>Supabase Connection Test</h2>
      <p>{status}</p>
      {error && <p>{error}</p>}
    </main>
  );
}

export default App;
