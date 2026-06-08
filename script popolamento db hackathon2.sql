-- Organizzatore

INSERT INTO public.organizzatore (email, password, nome, cognome) VALUES
('mario.rossi@organizzatori.it', 'securePass123', 'Mario', 'Rossi'),
('luigi.verdi@organizzatori.it', 'admin2026!', 'Luigi', 'Verdi'),
('anna.neri@organizzatori.it', 'hackfest_secret', 'Anna', 'Neri');


-- Giudice

INSERT INTO public.giudice (email, password, nome, cognome) VALUES
('claudio.gialli@giudici.it', 'votoSicuro789', 'Claudio', 'Gialli'),
('elena.bianchi@giudici.it', 'pwdElena101', 'Elena', 'Bianchi'),
('fabio.viola@giudici.it', 'eval2026_pass', 'Fabio', 'Viola');


-- Hackathon


INSERT INTO public.hackathon (titolo, sede, data_inizio, data_fine, max_iscritti, max_dim_team, id_organizzatore) VALUES
('AI & Deep Learning Hack 2027', 'Napoli - Complesso MSA', '2027-10-15', '2027-10-17', 100, 5, 1),
('Web Dev CyberChallenge 2027', 'Online - Piattaforma Teams', '2027-11-20', '2027-11-22', 150, 4, 2);


-- Team


INSERT INTO public.team (nome_team, data_creazione, id_hackathon) VALUES
('Neural Masters', '2026-06-01', 1), -- Team associato all'Hackathon 1
('Cyber Knights', '2026-06-02', 1),  -- Altro team associato all'Hackathon 1
('Web Wizards', '2026-06-02', 2);    -- Team associato all'Hackathon 2


-- Partecipante

INSERT INTO public.partecipante (email, password, nome, cognome, id_team) VALUES
('davide.niola@studenti.it', 'pwdDavide1', 'Davide', 'Niola', 1),     -- Membro del Team 1 (Neural Masters)
('antonio.esposito@studenti.it', 'pwdAnto2', 'Antonio', 'Esposito', 1), -- Altro membro del Team 1 (Neural Masters)
('francesca.deluca@studenti.it', 'pwdFran3', 'Francesca', 'De Luca', NULL), -- Partecipante Libero (per i test)
('giovanni.muciaccia@studenti.it', 'pwdGio4', 'Giovanni', 'Muciaccia', 2), -- Membro del Team 2 (Cyber Knights)
('silvia.romano@studenti.it', 'pwdSilvia5', 'Silvia', 'Romano', NULL);     -- Altro Partecipante Libero (per i test)


-- Problema

INSERT INTO public.problema (descrizione, id_hackathon) VALUES
('Ottimizzazione di un modello predittivo per ridurre i tempi di inferenza su dispositivi Edge.', 1), -- Associato all''Hackathon 1
('Sviluppo di una piattaforma e-commerce resiliente ad attacchi di tipo SQL Injection e XSS.', 2);     -- Associato all''Hackathon 2


-- Progres_Updtate

INSERT INTO public.progress_update (documento, data_caricamento, id_team) VALUES
('https://storage.hackathon.it/updates/team1_milestone1.pdf', '2026-06-10', 1), -- Aggiornamento per il Team 1
('https://storage.hackathon.it/updates/team1_final_pitch.pptx', '2026-06-15', 1), -- Secondo aggiornamento per il Team 1
('https://storage.hackathon.it/updates/team2_repository_link.txt', '2026-06-12', 2); -- Aggiornamento per il Team 2


-- Commento

INSERT INTO public.commento (testo_commento, data_commento, id_giudice, id_update) VALUES
('Ottima architettura per la milestone 1. Attenzione ai requisiti di memoria.', '2026-06-11', 1, 1), -- Giudice 1 commenta l'update 1
('Il pitch finale è ben strutturato, ma vi consiglio di approfondire il modello di business.', '2026-06-16', 2, 2), -- Giudice 2 commenta l'update 2
('Il link al codice funziona correttamente. Analizzerò i singoli commit a breve.', '2026-06-13', 2, 3); -- Giudice 2 commenta l'update 3


-- Richiesta_Adesione

INSERT INTO public.richiesta_adesione (id_team, id_partecipante, messaggio_motivazionale, stato_richiesta) VALUES
(1, 2, 'Ciao, mi unisco al team come concordato su Telegram!', 'accettata'), -- Storica: Antonio è entrato nel Team 1
(1, 3, 'Sono un esperto di PyTorch e mi piacerebbe molto lavorare con voi.', 'inviata'), -- Francesca (libera) si candida per il Team 1
(2, 5, 'Lavoro molto bene sul backend e sulla sicurezza informatica.', 'inviata'); -- Silvia (libera) si candida per il Team 2


-- Iscrizione

INSERT INTO public.iscrizione (id_hackathon, id_partecipante, data_iscrizione) VALUES
(1, 1, '2026-05-15'), -- Davide Niola iscritto all'Hackathon 1
(1, 2, '2026-05-15'), -- Antonio Esposito iscritto all'Hackathon 1
(1, 3, '2026-05-16'), -- Francesca De Luca iscritta all'Hackathon 1
(1, 4, '2026-05-17'), -- Giovanni Muciaccia iscritto all'Hackathon 1
(2, 5, '2026-05-18'); -- Silvia Romano iscritta all'Hackathon 2


-- Valutazione

INSERT INTO public.valutazione (id_giudice, id_team, voto, data_voto) VALUES
(1, 1, 9, '2026-06-20'), -- Giudice 1 vota il Team 1 (Neural Masters)
(2, 1, 8, '2026-06-20'), -- Giudice 2 vota il Team 1 (Neural Masters)
(1, 2, 7, '2026-06-21'), -- Giudice 1 vota il Team 2 (Cyber Knights)
(3, 3, 10, '2026-06-22'); -- Giudice 3 vota il Team 3 (Web Wizards)


-- Invito

INSERT INTO public.invito (id_giudice, id_hackathon, stato_invito, data_invito, id_organizzatore) VALUES
(1, 1, 'accettato', '2026-05-10', 1), -- L''organizzatore 1 ha invitato il giudice 1 all''Hackathon 1 (Accettato)
(2, 1, 'accettato', '2026-05-11', 1), -- L''organizzatore 1 ha invitato il giudice 2 all''Hackathon 1 (Accettato)
(2, 2, 'accettato', '2026-05-12', 2), -- L''organizzatore 2 ha invitato il giudice 2 all''Hackathon 2 (Accettato)
(3, 2, 'accettato', '2026-05-12', 2), -- L''organizzatore 2 ha invitato il giudice 3 all''Hackathon 2 (Accettato)
(3, 1, 'rifiutato', '2026-05-13', 1);  -- L''organizzatore 1 ha invitato il giudice 3 all''Hackathon 1 (Rifiutato)

-- Pubblica

INSERT INTO public.pubblica (id_giudice, id_problema) VALUES
(1, 1), -- Il Giudice 1 pubblica/gestisce il Problema 1
(2, 1), -- Il Giudice 2 pubblica/gestisce il Problema 1
(2, 2), -- Il Giudice 2 pubblica/gestisce il Problema 2
(3, 2); -- Il Giudice 3 pubblica/gestisce il Problema 2