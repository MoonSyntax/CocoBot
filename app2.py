from flask import Flask, request, jsonify
from flask_cors import CORS
from pyswip import Prolog

app = Flask(__name__)
CORS(app)

prolog = Prolog()
prolog.consult("coco.pl")  # Prolog file with your disease logic

# Initialize disease list and asked list
all_diseases = []
asked = set()
current_symptom = None

def reset_engine():
    global all_diseases, asked, current_symptom
    asked.clear()
    current_symptom = None
    prolog.consult("coco.pl")  # Re-consult the Prolog file to ensure it is always loaded
    all_diseases = [str(result["X"]) for result in prolog.query("disease(X, _)")]
    print("[Reset] Diseases loaded:", all_diseases)

reset_engine()

# Get next symptom to ask
def get_next_symptom():
    for d in all_diseases:
        query = f"disease({d}, Symptoms)"
        for result in prolog.query(query):
            for s in result["Symptoms"]:
                s = str(s)
                if s not in asked:  # Ensure you ask each symptom only once
                    asked.add(s)
                    return s
    return None


@app.route("/", methods=["GET"])
def ask_question():
    global current_symptom
    if not all_diseases:
        return jsonify({"error": "No diseases left"})
    symptom = get_next_symptom()
    if symptom:
        current_symptom = symptom
        return jsonify({"question": symptom})
    else:
        # No symptoms left to ask, try final diagnosis
        diagnosis = list(prolog.query(f"diagnose(X)"))
        if diagnosis:
            disease = diagnosis[0]["X"]
            advice = get_advice_for(disease)
            return jsonify({"diagnosis": disease, "advice": advice})
        else:
            return jsonify({"diagnosis": "Unknown", "advice": "Consult an expert."})

@app.route("/answer", methods=["POST"])
def receive_answer():
    global all_diseases, current_symptom
    data = request.get_json()
    user_response = data["response"]
    symptom = data["symptom"]

    # If user answers "no", remove diseases that do not have this symptom
    if user_response == "no":
        all_diseases = [d for d in all_diseases if not symptom_in_disease(symptom, d)]
    
    # If user answers "yes", keep only diseases that have this symptom
    if user_response == "yes":
        all_diseases = [d for d in all_diseases if symptom_in_disease(symptom, d)]
    
    # If no diseases match, reset and ask the next question
    if not all_diseases:
        reset_engine()
        return jsonify({"diagnosis": "Unknown", "advice": "Consult an expert.", "question": get_next_symptom()})

    # If only one disease remains, give the diagnosis and advice
    if len(all_diseases) == 1:
        disease = all_diseases[0]
        advice = get_advice_for(disease)
        return jsonify({"diagnosis": disease, "advice": advice})

    # If there are still multiple possible diseases, ask the next symptom
    next_symptom = get_next_symptom()
    if next_symptom:
        current_symptom = next_symptom
        return jsonify({"question": next_symptom})

    # If no symptoms are left, finalize the diagnosis
    return jsonify({"diagnosis": "Unknown", "advice": "Consult an expert."})


def symptom_in_disease(symptom, disease):
    query = f"disease({disease}, Symptoms)"
    results = list(prolog.query(query))
    if not results:
        return False
    return str(symptom) in [str(s) for s in results[0]["Symptoms"]]

def get_advice_for(disease):
    results = list(prolog.query(f"advice({disease}, Advice)"))
    if results:
        return results[0]["Advice"]
    return "No advice found."

@app.route("/reset", methods=["GET"])
def reset():
    reset_engine()
    return jsonify({
        "status": "reset done",
        "diseases": all_diseases,
        "asked": list(asked)
    })


if __name__ == "__main__":
    app.run(debug=True)
