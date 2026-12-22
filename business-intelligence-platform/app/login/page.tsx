"use client";

import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { getSupabase } from "@/lib/supabase";

export default function LoginPage() {
  const router = useRouter();
  const [mode, setMode] = useState<"signin" | "signup">("signin");
  const [name, setName] = useState("");
  const [company, setCompany] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setMessage("");
    const supabase = getSupabase();
    if (!supabase) {
      setError("Authentication is not configured. Add the Supabase URL and publishable/anon key to the environment first.");
      return;
    }
    setBusy(true);
    try {
      if (mode === "signup") {
        const { data, error: authError } = await supabase.auth.signUp({
          email,
          password,
          options: { data: { full_name: name, organization_name: company } }
        });
        if (authError) throw authError;
        if (data.session) router.replace("/");
        else setMessage("Account created. Check your email to confirm the address, then sign in. Your organization and Head Office branch are created by the database trigger.");
      } else {
        const { error: authError } = await supabase.auth.signInWithPassword({ email, password });
        if (authError) throw authError;
        router.replace("/");
      }
    } catch (e) {
      setError(e instanceof Error ? e.message : "Authentication failed. Please try again.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="auth-shell">
      <section className="auth-card">
        <div className="brand auth-brand">NEXUS <span>BI</span></div>
        <p className="auth-eyebrow">BUSINESS INTELLIGENCE PLATFORM</p>
        <h1>{mode === "signin" ? "Welcome back" : "Create your workspace"}</h1>
        <p className="auth-copy">{mode === "signin" ? "Sign in to access your company workspace." : "Start with a secure, separate workspace for your organization."}</p>
        <form onSubmit={submit} className="auth-form">
          {mode === "signup" && <>
            <label>Full name<input required value={name} onChange={e => setName(e.target.value)} autoComplete="name" /></label>
            <label>Company name<input required value={company} onChange={e => setCompany(e.target.value)} /></label>
          </>}
          <label>Work email<input required type="email" value={email} onChange={e => setEmail(e.target.value)} autoComplete="email" /></label>
          <label>Password<input required minLength={8} type="password" value={password} onChange={e => setPassword(e.target.value)} autoComplete={mode === "signin" ? "current-password" : "new-password"} /></label>
          {error && <p className="auth-error" role="alert">{error}</p>}
          {message && <p className="auth-success" role="status">{message}</p>}
          <button disabled={busy} type="submit">{busy ? "Please wait…" : mode === "signin" ? "Sign in" : "Create account"}</button>
        </form>
        <button className="auth-switch" onClick={() => { setMode(mode === "signin" ? "signup" : "signin"); setError(""); setMessage(""); }}>
          {mode === "signin" ? "New to Nexus BI? Create an account" : "Already registered? Sign in"}
        </button>
        <p className="auth-foot">INR default · Organization-isolated workspace · Supabase Auth</p>
      </section>
    </main>
  );
}
