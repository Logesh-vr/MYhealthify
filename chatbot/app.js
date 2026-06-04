/* ============================================================
   HealthSQL — Gemini-powered SQL Chatbot
   Uses Google Gemini API + Node.js backend to connect to
   PostgreSQL (Neon) database for health management system
   ============================================================ */

// ── API Base URL ─────────────────────────────────────────────
const API_BASE = window.location.origin;

// ── Initialize backend connection ────────────────────────────
async function initDB() {
  try {
    const response = await fetch(`${API_BASE}/api/health`);
    if (response.ok) {
      const data = await response.json();
      console.log("✅ Connected to PostgreSQL database:", data.timestamp);
    } else {
      console.warn("⚠️ Backend health check failed");
    }
  } catch (e) {
    console.error("❌ Cannot connect to backend:", e.message);
  }
}

// ── Backend API call to process query ────────────────────────
// The backend handles Gemini API call + SQL execution
async function callBackendAPI(userQuestion) {
  const response = await fetch(`${API_BASE}/api/query`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ question: userQuestion })
  });

  if (!response.ok) {
    const err = await response.json();
    throw new Error(err.error || "API request failed");
  }

  const data = await response.json();
  if (!data.success) {
    throw new Error(data.error || "Query execution failed");
  }

  return {
    sql: data.sql,
    explanation: data.explanation,
    columns: data.columns,
    rows: data.rows,
    rowCount: data.rowCount
  };
}

// ── SQL Syntax Highlighting ──────────────────────────────────
function highlightSQL(sql) {
  const keywords = /\b(SELECT|FROM|WHERE|JOIN|LEFT|RIGHT|INNER|OUTER|ON|GROUP BY|ORDER BY|HAVING|LIMIT|AS|AND|OR|NOT|IN|IS|NULL|DISTINCT|CASE|WHEN|THEN|ELSE|END|WITH|UNION|ALL|INSERT|UPDATE|DELETE|CREATE|DROP|TABLE|VIEW|BY|ROUND|SUM|COUNT|AVG|MAX|MIN|DATE|CAST|COALESCE|ROW_NUMBER|OVER|PARTITION)\b/gi;
  const functions = /\b(ROUND|SUM|COUNT|AVG|MAX|MIN|COALESCE|DATE|CAST|ROW_NUMBER|TO_DATE|EXTRACT|NOW|INTERVAL)\b/gi;
  const strings = /'([^']*)'/g;
  const numbers = /\b(\d+\.?\d*)\b/g;
  const comments = /--.*/g;

  let h = sql
    .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    .replace(comments, m => `<span class="cmt">${m}</span>`)
    .replace(strings, (m, g) => `<span class="str">'${g}'</span>`)
    .replace(numbers, m => `<span class="num">${m}</span>`)
    .replace(keywords, m => `<span class="kw">${m.toUpperCase()}</span>`)
    .replace(functions, m => `<span class="fn">${m}</span>`);
  return h;
}

// ── DOM Helpers ──────────────────────────────────────────────
const messagesContainer = document.getElementById("messages");
const welcomeScreen = document.getElementById("welcomeScreen");
const userInput = document.getElementById("userInput");
const sendBtn = document.getElementById("sendBtn");

function hideWelcome() {
  if (welcomeScreen && welcomeScreen.parentNode) {
    welcomeScreen.style.opacity = "0";
    welcomeScreen.style.transform = "scale(0.95)";
    welcomeScreen.style.transition = "all 0.3s ease";
    setTimeout(() => welcomeScreen.remove(), 300);
  }
}

function scrollBottom() {
  messagesContainer.scrollTop = messagesContainer.scrollHeight;
}

function createUserMessage(text) {
  const div = document.createElement("div");
  div.className = "message user";
  div.innerHTML = `
    <span class="msg-label">You</span>
    <div class="msg-bubble">${escapeHTML(text)}</div>
  `;
  messagesContainer.appendChild(div);
  scrollBottom();
}

function createThinking() {
  const div = document.createElement("div");
  div.className = "message assistant";
  div.id = "thinkingMsg";
  div.innerHTML = `
    <span class="msg-label">HealthSQL AI</span>
    <div class="thinking-msg">
      <div class="thinking-dots"><span></span><span></span><span></span></div>
      <span>Generating SQL query…</span>
    </div>
  `;
  messagesContainer.appendChild(div);
  scrollBottom();
  return div;
}

function removeThinking() {
  const el = document.getElementById("thinkingMsg");
  if (el) el.remove();
}

function createAssistantMessage(sql, explanation, queryResult) {
  const div = document.createElement("div");
  div.className = "message assistant";

  // SQL block
  const sqlId = "sql-" + Date.now();
  let sqlBlock = `
    <div class="sql-block">
      <div class="sql-block-header">
        <span class="sql-block-label">Generated SQL</span>
        <button class="copy-btn" id="${sqlId}" onclick="copySQL('${sqlId}', this)">
          <svg width="12" height="12" viewBox="0 0 12 12" fill="currentColor"><rect x="2" y="2" width="7" height="7" rx="1" fill="none" stroke="currentColor" stroke-width="1.2"/><rect x="0" y="0" width="7" height="7" rx="1" fill="none" stroke="currentColor" stroke-width="1.2"/></svg>
          Copy
        </button>
      </div>
      <pre class="sql-code" id="code-${sqlId}">${highlightSQL(sql)}</pre>
    </div>
  `;
  document.currentSQL = document.currentSQL || {};
  document.currentSQL[sqlId] = sql;

  // Explanation
  let explBlock = `
    <div class="explanation-block">${escapeHTML(explanation)}</div>
  `;

  // Results table
  let resultsBlock = "";
  if (queryResult.rowCount === 0) {
    resultsBlock = `
      <div class="results-block">
        <div class="results-block-header">
          <span class="results-label">Query Results</span>
          <span class="row-count">0 rows</span>
        </div>
        <div style="padding:20px;text-align:center;color:var(--text-muted);font-size:13px;">No results found for the given query.</div>
      </div>
    `;
  } else {
    const headerCells = queryResult.columns
      .map(c => `<th>${escapeHTML(c)}</th>`).join("");
    const rows = queryResult.rows.map(row => {
      const cells = row.map((cell, i) => {
        const col = queryResult.columns[i].toLowerCase();
        let cls = "";
        if (typeof cell === "number") cls = "td-number";
        if (col === "name" || col.includes("name")) cls = "td-name";
        const val = cell === null ? '<span style="color:var(--text-muted)">NULL</span>' : escapeHTML(String(cell));
        return `<td class="${cls}">${val}</td>`;
      }).join("");
      return `<tr>${cells}</tr>`;
    }).join("");

    resultsBlock = `
      <div class="results-block">
        <div class="results-block-header">
          <span class="results-label">Query Results</span>
          <span class="row-count">${queryResult.rowCount} row${queryResult.rowCount !== 1 ? "s" : ""}</span>
        </div>
        <div class="results-scroll">
          <table>
            <thead><tr>${headerCells}</tr></thead>
            <tbody>${rows}</tbody>
          </table>
        </div>
      </div>
    `;
  }

  div.innerHTML = `
    <span class="msg-label">HealthSQL AI</span>
    ${sqlBlock}
    ${explBlock}
    ${resultsBlock}
  `;
  messagesContainer.appendChild(div);
  scrollBottom();
}

function createErrorMessage(errText) {
  const div = document.createElement("div");
  div.className = "message assistant";
  div.innerHTML = `
    <span class="msg-label">HealthSQL AI</span>
    <div class="error-block">⚠️ ${escapeHTML(errText)}</div>
  `;
  messagesContainer.appendChild(div);
  scrollBottom();
}

function escapeHTML(s) {
  return String(s)
    .replace(/&/g, "&amp;").replace(/</g, "&lt;")
    .replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

window.copySQL = function (id, btn) {
  const sql = document.currentSQL?.[id] || "";
  navigator.clipboard.writeText(sql).then(() => {
    btn.textContent = "✓ Copied!";
    btn.classList.add("copied");
    setTimeout(() => {
      btn.innerHTML = `<svg width="12" height="12" viewBox="0 0 12 12" fill="currentColor"><rect x="2" y="2" width="7" height="7" rx="1" fill="none" stroke="currentColor" stroke-width="1.2"/><rect x="0" y="0" width="7" height="7" rx="1" fill="none" stroke="currentColor" stroke-width="1.2"/></svg> Copy`;
      btn.classList.remove("copied");
    }, 2000);
  });
};

// ── Main send flow ───────────────────────────────────────────
async function handleSend() {
  const question = userInput.value.trim();
  if (!question) return;

  hideWelcome();
  userInput.value = "";
  userInput.style.height = "auto";
  sendBtn.disabled = true;

  createUserMessage(question);
  const thinking = createThinking();

  try {
    // Call backend API which handles Gemini SQL generation + execution
    const queryResult = await callBackendAPI(question);

    removeThinking();

    // Render the response with SQL, explanation, and results
    createAssistantMessage(
      queryResult.sql,
      queryResult.explanation,
      {
        columns: queryResult.columns,
        rows: queryResult.rows,
        rowCount: queryResult.rowCount
      }
    );

  } catch (err) {
    removeThinking();
    createErrorMessage("Failed to get a response: " + err.message);
  } finally {
    sendBtn.disabled = false;
    userInput.focus();
  }
}

// ── Events ───────────────────────────────────────────────────
sendBtn.addEventListener("click", handleSend);

userInput.addEventListener("keydown", e => {
  if (e.key === "Enter" && !e.shiftKey) {
    e.preventDefault();
    handleSend();
  }
});

// Auto-resize textarea
userInput.addEventListener("input", () => {
  userInput.style.height = "auto";
  userInput.style.height = Math.min(userInput.scrollHeight, 150) + "px";
});

// Suggestion chips
document.querySelectorAll(".suggestion-chip").forEach(btn => {
  btn.addEventListener("click", () => {
    userInput.value = btn.dataset.q;
    userInput.focus();
    userInput.dispatchEvent(new Event("input"));
    // On mobile, also send
    if (window.innerWidth < 768) handleSend();
  });
});

// Menu toggle
document.getElementById("menuBtn").addEventListener("click", () => {
  const sidebar = document.querySelector(".sidebar");
  sidebar.classList.toggle("open");
  sidebar.classList.toggle("collapsed");
});

// ── Init ─────────────────────────────────────────────────────
(async () => {
  try {
    await initDB();
  } catch (e) {
    console.error("DB init failed:", e);
  }
})();
