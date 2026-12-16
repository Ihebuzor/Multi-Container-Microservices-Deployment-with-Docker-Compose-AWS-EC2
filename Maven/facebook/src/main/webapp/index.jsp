<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Agentic AI Weather Predictor</title>
  <style>
    :root {
      --bg: #0f172a;
      --panel: #1e293b;
      --border: #334155;
      --text: #f8fafc;
      --muted: #94a3b8;
      --accent: #38bdf8;
      --thought: #a78bfa;
      --action: #fbbf24;
      --obs: #34d399;
    }

    * { box-sizing: border-box; font-family: system-ui, -apple-system, sans-serif; }

    body {
      margin: 0;
      background: var(--bg);
      color: var(--text);
      display: flex;
      justify-content: center;
      padding: 2rem 1rem;
    }

    .container {
      width: 100%;
      max-width: 820px;
      display: flex;
      flex-direction: column;
      gap: 1.25rem;
    }

    header h1 {
      margin: 0;
      font-size: 1.5rem;
      color: var(--accent);
    }

    header p {
      margin: 0.35rem 0 0;
      color: var(--muted);
      font-size: 0.95rem;
    }

    .input-bar {
      display: flex;
      gap: 0.75rem;
    }

    input {
      flex: 1;
      padding: 0.85rem 1rem;
      border-radius: 8px;
      border: 1px solid var(--border);
      background: var(--panel);
      color: var(--text);
      font-size: 1rem;
      outline: none;
    }

    input:focus { border-color: var(--accent); }

    button {
      padding: 0.85rem 1.4rem;
      border-radius: 8px;
      border: none;
      background: var(--accent);
      color: #0f172a;
      font-weight: 700;
      cursor: pointer;
      transition: opacity 0.2s;
    }

    button:disabled { opacity: 0.5; cursor: not-allowed; }

    .trace-box {
      background: var(--panel);
      border: 1px solid var(--border);
      border-radius: 10px;
      padding: 1.25rem;
      display: flex;
      flex-direction: column;
      gap: 0.85rem;
      min-height: 220px;
    }

    .step {
      padding: 0.75rem 1rem;
      border-radius: 6px;
      background: rgba(15, 23, 42, 0.6);
      border-left: 4px solid var(--muted);
      font-size: 0.92rem;
      line-height: 1.45;
      animation: fadeIn 0.25s ease-out;
    }

    .step.thought { border-color: var(--thought); }
    .step.action  { border-color: var(--action); font-family: monospace; }
    .step.obs     { border-color: var(--obs); }

    .badge {
      display: inline-block;
      font-size: 0.72rem;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: 0.05em;
      margin-bottom: 0.25rem;
    }

    .thought .badge { color: var(--thought); }
    .action .badge  { color: var(--action); }
    .obs .badge     { color: var(--obs); }

    .final-card {
      background: linear-gradient(135deg, #1e293b, #0f172a);
      border: 1px solid var(--accent);
      border-radius: 10px;
      padding: 1.5rem;
      display: none;
      animation: fadeIn 0.35s ease-out;
    }

    .final-card h2 {
      margin: 0 0 0.75rem;
      font-size: 1.2rem;
      color: var(--accent);
    }

    .metrics {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
      gap: 0.75rem;
      margin: 1rem 0;
    }

    .metric {
      background: rgba(255, 255, 255, 0.04);
      padding: 0.75rem;
      border-radius: 8px;
      border: 1px solid var(--border);
    }

    .metric span { display: block; font-size: 0.8rem; color: var(--muted); }
    .metric strong { font-size: 1.2rem; }

    @keyframes fadeIn {
      from { opacity: 0; transform: translateY(4px); }
      to { opacity: 1; transform: translateY(0); }
    }
  </style>
</head>
<body>
  <div class="container">
    <header>
      <h1>Autonomous Weather Prediction Agent</h1>
      <p>Enter a city or question (e.g., <em>"Will I need an umbrella in Tokyo tomorrow?"</em>) to watch the agent plan, invoke tools, and synthesize a forecast.</p>
    </header>

    <div class="input-bar">
      <input id="queryInput" type="text" placeholder="e.g., Predict weather in Toronto for the next 48 hours..." value="Predict weather in Toronto" />
      <button id="runBtn">Run Agent</button>
    </div>

    <div class="trace-box" id="traceBox">
      <div style="color: var(--muted); font-size: 0.9rem;">Agent idle. Waiting for goal...</div>
    </div>

    <div class="final-card" id="finalCard"></div>
  </div>

  <script>
    const traceBox = document.getElementById("traceBox");
    const finalCard = document.getElementById("finalCard");
    const runBtn = document.getElementById("runBtn");
    const queryInput = document.getElementById("queryInput");

    const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

    function logStep(type, label, text) {
      const div = document.createElement("div");
      div.className = `step ${type}`;
      div.innerHTML = `<div class="badge">${label}</div><div>${text}</div>`;
      traceBox.appendChild(div);
      traceBox.scrollTop = traceBox.scrollHeight;
    }

    // --- AGENT TOOLBOX ---
    const Tools = {
      extract_location(prompt) {
        // Simple NLP heuristic to extract target city from natural language
        const cleaned = prompt
          .replace(/(predict|weather|forecast|in|for|tomorrow|today|next|hours|days|will|it|rain|what|is|the|\?)/gi, " ")
          .trim()
          .replace(/\s+/g, " ");
        return cleaned || "New York";
      },

      async geocode_city(city) {
        const url = `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(city)}&count=1&language=en&format=json`;
        const res = await fetch(url);
        const data = await res.json();
        if (!data.results || data.results.length === 0) {
          throw new Error(`Could not resolve coordinates for "${city}".`);
        }
        const loc = data.results[0];
        return {
          name: `${loc.name}, ${loc.country}`,
          lat: loc.latitude,
          lon: loc.longitude,
          timezone: loc.timezone
        };
      },

      async fetch_meteorological_data(lat, lon) {
        const url = `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}¤t=temperature_2m,relative_humidity_2m,pressure_msl,wind_speed_10m&hourly=temperature_2m,precipitation_probability,pressure_msl&forecast_days=3&timezone=auto`;
        const res = await fetch(url);
        if (!res.ok) throw new Error("Weather telemetry API failed.");
        return await res.json();
      },

      analyze_trend_and_predict(telemetry) {
        const current = telemetry.current;
        const hourly = telemetry.hourly;

        // Analyze next 24 hours vs 24-48 hours
        const next24Temps = hourly.temperature_2m.slice(0, 24);
        const day2Temps = hourly.temperature_2m.slice(24, 48);
        const next24Precip = hourly.precipitation_probability.slice(0, 24);
        const pressureTrend = hourly.pressure_msl[23] - hourly.pressure_msl[0];

        const avgTemp24 = (next24Temps.reduce((a, b) => a + b, 0) / next24Temps.length).toFixed(1);
        const avgTemp48 = (day2Temps.reduce((a, b) => a + b, 0) / day2Temps.length).toFixed(1);
        const maxRainProb = Math.max(...next24Precip);

        // Barometric & thermal heuristic reasoning
        let frontPrediction = "Stable atmospheric pressure; conditions will remain consistent.";
        if (pressureTrend < -4) {
          frontPrediction = "Rapid barometric pressure drop detected — an approaching low-pressure front likely brings unsettled weather or precipitation.";
        } else if (pressureTrend > 4) {
          frontPrediction = "Rising barometric pressure — clearing skies and drier conditions expected.";
        }

        const tempDelta = (avgTemp48 - avgTemp24).toFixed(1);
        const tempDirection = tempDelta > 1 ? `warming by ~${tempDelta}°C` : tempDelta < -1 ? `cooling by ~${Math.abs(tempDelta)}°C` : "holding steady";

        return {
          currentTemp: current.temperature_2m,
          humidity: current.relative_humidity_2m,
          wind: current.wind_speed_10m,
          pressure: current.pressure_msl,
          avgTemp24,
          avgTemp48,
          maxRainProb,
          pressureTrend: pressureTrend.toFixed(1),
          frontPrediction,
          tempDirection
        };
      }
    };

    // --- AUTONOMOUS AGENT LOOP ---
    async function runWeatherAgent(userGoal) {
      runBtn.disabled = true;
      traceBox.innerHTML = "";
      finalCard.style.display = "none";

      try {
        // Step 1: Goal decomposition
        logStep("thought", "Thought • Planning", `Received goal: "${userGoal}". I need to identify the target location, resolve its geographic coordinates, pull atmospheric telemetry, and model short-term trends.`);
        await sleep(500);

        // Step 2: Entity extraction & Geocoding tool
        const targetCity = Tools.extract_location(userGoal);
        logStep("action", "Action • Tool Call", `geocode_city(city="${targetCity}")`);
        const geo = await Tools.geocode_city(targetCity);
        logStep("obs", "Observation", `Resolved <strong>${geo.name}</strong> (Lat: ${geo.lat}, Lon: ${geo.lon}, TZ: ${geo.timezone}).`);
        await sleep(500);

        // Step 3: Fetch Telemetry
        logStep("thought", "Thought • Data Acquisition", `Coordinates acquired. Fetching current surface readings and 72-hour hourly pressure, temperature, and precipitation probabilities.`);
        logStep("action", "Action • Tool Call", `fetch_meteorological_data(lat=${geo.lat}, lon=${geo.lon})`);
        const telemetry = await Tools.fetch_meteorological_data(geo.lat, geo.lon);
        logStep("obs", "Observation", `Telemetry ingested: Current Temp ${telemetry.current.temperature_2m}°C, Surface Pressure ${telemetry.current.pressure_msl} hPa, Humidity ${telemetry.current.relative_humidity_2m}%.`);
        await sleep(500);

        // Step 4: Predictive Synthesis
        logStep("thought", "Thought • Modeling", `Running barometric delta and thermal trajectory analysis across 24h and 48h windows to formulate prediction.`);
        logStep("action", "Action • Tool Call", `analyze_trend_and_predict(telemetry)`);
        const prediction = Tools.analyze_trend_and_predict(telemetry);
        logStep("obs", "Observation", `24h pressure delta: ${prediction.pressureTrend} hPa | Peak precip chance: ${prediction.maxRainProb}% | 48h trend: ${prediction.tempDirection}.`);
        await sleep(400);

        // Step 5: Final Output
        finalCard.innerHTML = `
          <h2>Agent Prediction Report: ${geo.name}</h2>
          <p>${prediction.frontPrediction} Over the next 48 hours, temperatures are projected to be <strong>${prediction.tempDirection}</strong> (24h avg: ${prediction.avgTemp24}°C → 48h avg: ${prediction.avgTemp48}°C).</p>
          <div class="metrics">
            <div class="metric"><span>Current Temp</span><strong>${prediction.currentTemp}°C</strong></div>
            <div class="metric"><span>Peak Rain Risk (24h)</span><strong>${prediction.maxRainProb}%</strong></div>
            <div class="metric"><span>Barometric Shift</span><strong>${prediction.pressureTrend} hPa</strong></div>
            <div class="metric"><span>Wind / Humidity</span><strong>${prediction.wind} km/h · ${prediction.humidity}%</strong></div>
          </div>
          <p style="color: var(--muted); font-size: 0.88rem; margin-bottom: 0;">
            <strong>Agent Advisory:</strong> ${prediction.maxRainProb >= 50 ? "High likelihood of precipitation—carry rain gear." : "Low precipitation risk; standard outdoor conditions expected."}
          </p>
        `;
        finalCard.style.display = "block";
      } catch (err) {
        logStep("obs", "Error • Recovery Failed", err.message);
      } finally {
        runBtn.disabled = false;
      }
    }

    runBtn.addEventListener("click", () => {
      if (queryInput.value.trim()) runWeatherAgent(queryInput.value.trim());
    });

    queryInput.addEventListener("keydown", (e) => {
      if (e.key === "Enter" && queryInput.value.trim()) {
        runWeatherAgent(queryInput.value.trim());
      }
    });
  </script>
</body>
</html>
