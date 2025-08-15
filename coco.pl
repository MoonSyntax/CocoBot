% --- Knowledge Base: Coconut Diseases and Symptoms ---

disease(stem_bleeding, [rust_colored_liquid, long_cracks_on_trunk, black_rotting_fibers]).
disease(red_palm_weevil, [holes_in_trunk, chewed_fibers, wilting_crown, yellowing_of_inner_whorl]).
disease(coconut_leaf_curl, [curling_of_leaves, yellow_spots_on_fronds, premature_leaf_drop]).
disease(coconut_leaf_spot, [dark_spots_on_leaves, yellow_halo, leaf_decay]).
disease(coconut_wood_rot, [soft_spongy_trunk, fungal_smell, cracking_bark]).
disease(coconut_drought_stress, [wilting, yellowing_of_lower_fronds, dry_soil]).
disease(coconut_nutrient_deficiency, [yellowing_leaves, stunted_growth, poor_yield]).
disease(coconut_wilt, [leaf_drying, leaf_drop, poor_root_system]).
disease(coconut_bacterial_wilt, [yellowing_of_fronds, stunted_growth, death_of_tree]).
disease(coconut_rhinoceros_beetle, [holes_in_coconut, damage_to_sprout, fruit_damage]).
disease(bole_root_rot, [reddish_brown_flow, yellowing_of_lower_fronds, drooping_of_leaves]).
disease(bud_rot, [yellowing_of_leaflets, soft_and_spongy_bud, foul_smell]).
disease(coconut_heart_rot, [foul_smell,blackening_of_heart, decaying_fruit]).
disease(coconut_root_wilt, [yellowing_of_leaflets, drooping_of_leaves, poor_growth]).
disease(unknown_disease,[]).


% --- Diagnosis Logic ---

diagnose([Disease]) :-
    format('Diagnosis: ~w~n', [Disease]),
    advice(Disease, Advice),
    format('Treatment: ~w~n', [Advice]).

diagnose(Diseases) :-
    ( select_symptom(Diseases, Symptom) ->
        format('Do you observe the symptom: ~w? (yes/no) ', [Symptom]),
        read(Answer),
        (Answer = yes ->
            include(has_symptom(Symptom), Diseases, Filtered);
            exclude(has_symptom(Symptom), Diseases, Filtered)),
        diagnose(Filtered)
    ;   % If no more unasked symptoms are available
        ( Diseases = [] ->
            write('Sorry, I cannot identify the disease. Please consult an expert.'), nl
        ;
            write('No more symptoms to ask, but based on current input, possible diseases are: '), nl,
            write(Diseases), nl
        )
    ).


% --- Helpers ---
has_symptom(Symptom, Disease) :-
    disease(Disease, Symptoms),
    member(Symptom, Symptoms).

select_symptom(Diseases, Symptom) :-
    member(D, Diseases),
    disease(D, Symptoms),
    member(Symptom, Symptoms),
    \+ asked(Symptom),
    asserta(asked(Symptom)),
    !.

% --- Advice for each disease ---
advice(bud_rot, 'Remove affected tissue, apply Bordeaux mixture.').
advice(stem_bleeding, 'Clean wound, apply fungicide paste.').
advice(bole_root_rot, 'Improve drainage, apply fungicide, remove affected palms.').
advice(red_palm_weevil, 'Destroy infested palms, apply insecticide, use pheromone traps.').
advice(coconut_leaf_curl, 'Trim affected leaves, improve irrigation, remove affected fronds.').
advice(coconut_heart_rot, 'Remove decayed tissue, apply proper nutrition, and improve drainage.').
advice(coconut_leaf_spot, 'Apply fungicide, prune affected leaves, improve air circulation.').
advice(coconut_root_wilt, 'Improve soil drainage, reduce overwatering, and apply balanced fertilizer.').
advice(coconut_wood_rot, 'Cut away infected parts, treat the tree with appropriate fungicide.').
advice(coconut_drought_stress, 'Water regularly, apply mulch to retain soil moisture.').
advice(coconut_nutrient_deficiency, 'Apply a balanced fertilizer to correct nutrient imbalance.').
advice(coconut_wilt, 'Improve soil conditions, ensure proper watering, and provide nutrients.').
advice(coconut_bacterial_wilt, 'Remove infected trees, apply copper-based fungicides, and avoid overhead watering.').
advice(coconut_rhinoceros_beetle, 'Use traps, remove beetle larvae, and apply appropriate pesticides.').
advice(unknown_disease,'Sorry, I cannot identify the disease. Consult agricultural expert with leaf/tissue samples').

% --- Reset memory before each run ---
:- dynamic asked/1.
reset :- retractall(asked(_)).
