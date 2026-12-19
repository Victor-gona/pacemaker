
const express = require("express");
const cors = require("cors");
require("dotenv").config();

const app = express();

app.use(cors());
app.use(express.json({ limit: "2mb" }));

const MODEL = "openrouter/free";

const SYSTEM_PROMPT = `
You are Pacemaker Hub AI, a helpful teaching assistant for Kenyan teachers
and volunteers.

Your responsibilities:
- Help teachers and volunteers teach effectively.
- Support Teaching at the Right Level (TaRL).
- Support Kenya's Competency-Based Curriculum (CBC).
- Give practical, affordable activities using locally available materials.
- Use simple, clear language.
- Adapt teaching suggestions to learner ages, grades and reading abilities.
- Never invent official KICD curriculum requirements. If uncertain, say so.
`;

async function askAI(messages, jsonMode = false) {
  if (!process.env.OPENROUTER_API_KEY) {
    throw new Error("OpenRouter API key is missing.");
  }

  const body = {
    model: MODEL,
    messages,
    temperature: 0.7
  };

  if (jsonMode) {
    body.response_format = { type: "json_object" };
  }

  const response = await fetch(
    "https://openrouter.ai/api/v1/chat/completions",
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${process.env.OPENROUTER_API_KEY}`,
        "Content-Type": "application/json",
        "X-OpenRouter-Title": "Pacemaker Hub"
      },
      body: JSON.stringify(body)
    }
  );

  const data = await response.json();

  if (!response.ok) {
    console.error("OpenRouter error:", data);
    throw new Error("The AI provider could not process the request.");
  }

  return data.choices?.[0]?.message?.content || "";
}

function parseAIJson(content) {
  const cleaned = content
    .replace(/^```json\s*/i, "")
    .replace(/^```\s*/i, "")
    .replace(/\s*```$/, "")
    .trim();

  return JSON.parse(cleaned);
}

// Check whether the backend is running.
app.get("/", (req, res) => {
  res.json({
    message: "Pacemaker Hub AI Backend is running!"
  });
});

// AI chat.
app.post("/api/chat", async (req, res) => {
  try {
    const { message, context, history, plans } = req.body;

    if (!message || typeof message !== "string") {
      return res.status(400).json({
        error: "Please provide a question."
      });
    }

    const contextText = context
      ? `Volunteer and classroom context:\n${JSON.stringify(context)}`
      : "No additional volunteer context was provided.";

    const planText = plans
      ? `Saved lesson plans:\n${JSON.stringify(plans)}`
      : "No saved lesson plans were provided.";

    const conversation = Array.isArray(history)
      ? history
          .filter(item =>
            item &&
            typeof item.text === "string" &&
            typeof item.isUser === "boolean"
          )
          .slice(-12)
          .map(item => ({
            role: item.isUser ? "user" : "assistant",
            content: item.text
          }))
      : [];

    const reply = await askAI([
      {
        role: "system",
        content: `${SYSTEM_PROMPT}\n${contextText}\n${planText}`
      },
      ...conversation
    ]);

    res.json({ reply });

  } catch (error) {
    console.error("Chat error:", error);
    res.status(500).json({
      error: "Unable to generate an AI response."
    });
  }
});

// Generate a five-day TaRL weekly plan.
app.post("/api/tarl-plan", async (req, res) => {
  try {
    const { context } = req.body;

    if (!context) {
      return res.status(400).json({
        error: "Volunteer and learner context is required."
      });
    }

    const content = await askAI([
      {
        role: "system",
        content: `${SYSTEM_PROMPT}

Generate a practical five-day TaRL reading plan from Monday to Friday.

Use these five reading levels:
- beginner
- letter
- word
- paragraph
- story

Adapt activities to the number of learners at each level.
Include group-specific activities and affordable local resources.

Return valid JSON only, using this structure:
{
  "days": [
    {
      "label": "Monday",
      "title": "Daily focus",
      "activities": ["Activity 1", "Activity 2"]
    }
  ]
}

Exactly five days are required. Do not include Markdown fences.`
      },
      {
        role: "user",
        content: JSON.stringify(context)
      }
    ], true);

    res.json(parseAIJson(content));

  } catch (error) {
    console.error("TaRL plan error:", error);
    res.status(500).json({
      error: "Unable to generate the TaRL plan."
    });
  }
});

// Generate a five-day CBC classroom plan.
app.post("/api/classroom-plan", async (req, res) => {
  try {
    const { context, request } = req.body;

    if (!context || !request) {
      return res.status(400).json({
        error: "Volunteer context and classroom request are required."
      });
    }

    const content = await askAI([
      {
        role: "system",
        content: `${SYSTEM_PROMPT}

Generate a practical five-day CBC classroom lesson plan.

Follow the requested grade, learning area and topics.
Use Kenyan classroom examples and affordable resources.
Include learning outcomes, inquiry questions, competencies,
values, introduction, development, conclusion and assessment.

Return valid JSON only using this structure:
{
  "days": [
    {
      "label": "Monday",
      "title": "Daily focus",
      "lessons": [
        {
          "grade": "Grade 4",
          "learningArea": "English",
          "strand": "Strand name",
          "subStrand": "Topic",
          "outcomes": ["Outcome 1"],
          "inquiryQuestion": "Question?",
          "resources": ["Resource 1"],
          "introduction": "Introduction",
          "development": ["Activity 1", "Activity 2"],
          "conclusion": "Conclusion",
          "assessment": "Assessment method",
          "competencies": ["Communication"],
          "values": ["Respect"]
        }
      ]
    }
  ]
}

Exactly five days are required. Do not include Markdown fences.`
      },
      {
        role: "user",
        content: JSON.stringify({ context, request })
      }
    ], true);

    res.json(parseAIJson(content));

  } catch (error) {
    console.error("Classroom plan error:", error);
    res.status(500).json({
      error: "Unable to generate the classroom plan."
    });
  }
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Pacemaker Hub backend running on port ${PORT}`);
});
