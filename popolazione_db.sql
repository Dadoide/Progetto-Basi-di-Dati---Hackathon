INSERT INTO public.utente (email, password, nome, cognome, tipo_utente) VALUES
('organizzatore@hack.it', 'admin', 'Marco', 'Boss', 'O'),      -- Diventerà ID 1
('giudice.uno@valuta.it', 'judge123', 'Elena', 'Critica', 'G'), -- ID 2
('giudice.due@valuta.it', 'judge123', 'Paolo', 'Severi', 'G'),  -- ID 3
('player.one@coder.it', 'dev123', 'Luca', 'Bit', 'P'),          -- ID 4
('player.two@coder.it', 'dev123', 'Sara', 'Logic', 'P'),        -- ID 5
('player.three@coder.it', 'dev123', 'Marta', 'Cloud', 'P');     -- ID 6

-- HACKATHON (Punta all'utente 1 che ora ESISTE sicuramente)
INSERT INTO public.hackathon (titolo, sede, data_inizio, data_fine, max_iscritti, max_dim_team, id_organizzatore) VALUES
('AI Revolution 2026', 'Milano', '2026-04-20', '2026-05-20', 100, 4, 1);

-- TEAM
INSERT INTO public.team (nome_team, data_creazione) VALUES ('I Bugstoppers', '2026-04-15');

-- ISCRIZIONI E ASSEGNAZIONE TEAM
INSERT INTO public.iscrizione (id_partecipante, id_hackathon, data_iscrizione) VALUES (4, 1, '2026-04-18'), (5, 1, '2026-04-18');
UPDATE public.utente SET id_team = 1 WHERE id_utente IN (4, 5);

-- INVITI E PROBLEMI
INSERT INTO public.invito (id_giudice, id_hackathon, stato_invito) VALUES (2, 1, 'A');
INSERT INTO public.pubblicazione_problema (id_giudice, id_hackathon, descrizione_problema) VALUES (2, 1, 'Test Problem');

-- VALUTAZIONI
INSERT INTO public.progress_update (documento, data_caricamento, id_team) VALUES ('Doc', CURRENT_DATE, 1);
INSERT INTO public.valutazione (id_giudice, id_team, voto, data_voto) VALUES (2, 1, 9, CURRENT_DATE);

-- ==========================================================
-- 1. NUOVI UTENTI (Eseguili di nuovo per sicurezza)
-- ==========================================================
-- Usiamo ON CONFLICT per evitare errori se li hai già inseriti prima
INSERT INTO public.utente (email, password, nome, cognome, tipo_utente) VALUES
('esperto.sicurezza@hack.it', 'pass123', 'Roberto', 'Rete', 'G'),
('hacker.one@coder.it', 'pass123', 'Fabio', 'Kernel', 'P'),
('hacker.two@coder.it', 'pass123', 'Giulia', 'Shell', 'P')
ON CONFLICT (email) DO NOTHING;

-- ==========================================================
-- 2. SECONDO HACKATHON
-- ==========================================================
INSERT INTO public.hackathon (titolo, sede, data_inizio, data_fine, max_iscritti, max_dim_team, id_organizzatore)
SELECT 'Cyber Security Challenge 2026', 'Torino', '2026-05-01', '2026-05-15', 50, 3, id_utente
FROM public.utente WHERE email = 'organizzatore@hack.it'
ON CONFLICT DO NOTHING;

-- ==========================================================
-- 3. NUOVO TEAM
-- ==========================================================
INSERT INTO public.team (nome_team, data_creazione) 
VALUES ('Root Access', '2026-04-25')
ON CONFLICT DO NOTHING;

-- ==========================================================
-- 4. ISCRIZIONI (Corretto per evitare il NULL dell'errore)
-- ==========================================================
-- Iscriviamo hacker.one
INSERT INTO public.iscrizione (id_partecipante, id_hackathon, data_iscrizione)
SELECT u.id_utente, h.id_hackathon, '2026-04-26'
FROM public.utente u, public.hackathon h
WHERE u.email = 'hacker.one@coder.it' 
AND h.titolo = 'Cyber Security Challenge 2026';

-- Iscriviamo hacker.two
INSERT INTO public.iscrizione (id_partecipante, id_hackathon, data_iscrizione)
SELECT u.id_utente, h.id_hackathon, '2026-04-26'
FROM public.utente u, public.hackathon h
WHERE u.email = 'hacker.two@coder.it' 
AND h.titolo = 'Cyber Security Challenge 2026';

-- ==========================================================
-- 5. ASSEGNAZIONE TEAM E RESTO (Commenti e Voti)
-- ==========================================================

-- Colleghiamo i player al team
UPDATE public.utente 
SET id_team = (SELECT id_team FROM public.team WHERE nome_team = 'Root Access' LIMIT 1)
WHERE email IN ('hacker.one@coder.it', 'hacker.two@coder.it');

-- Invitiamo il giudice
INSERT INTO public.invito (id_giudice, id_hackathon, stato_invito)
SELECT u.id_utente, h.id_hackathon, 'A'
FROM public.utente u, public.hackathon h
WHERE u.email = 'esperto.sicurezza@hack.it' AND h.titolo = 'Cyber Security Challenge 2026';

-- Problema
INSERT INTO public.pubblicazione_problema (id_giudice, id_hackathon, descrizione_problema)
SELECT u.id_utente, h.id_hackathon, 'Analisi vulnerabilità SQL Injection'
FROM public.utente u, public.hackathon h
WHERE u.email = 'esperto.sicurezza@hack.it' AND h.titolo = 'Cyber Security Challenge 2026';

-- Documento (Progress Update)
INSERT INTO public.progress_update (documento, data_caricamento, id_team)
SELECT 'Report Finale Vulnerabilità', CURRENT_DATE, id_team
FROM public.team WHERE nome_team = 'Root Access' LIMIT 1;

-- Commento
INSERT INTO public.commento (id_update, id_giudice, commento_giudice)
SELECT pu.id_update, u.id_utente, 'Ottima analisi tecnica.'
FROM public.progress_update pu, public.utente u
WHERE pu.documento = 'Report Finale Vulnerabilità' AND u.email = 'esperto.sicurezza@hack.it'
LIMIT 1;

-- Valutazione finale
INSERT INTO public.valutazione (id_giudice, id_team, voto, data_voto)
SELECT u.id_utente, t.id_team, 10, CURRENT_DATE
FROM public.utente u, public.team t
WHERE u.email = 'esperto.sicurezza@hack.it' AND t.nome_team = 'Root Access';

-- più utenti e team

-- ==========================================================
-- 1. UTENTI EXTRA (Nuovi partecipanti e giudici)
-- ==========================================================
INSERT INTO public.utente (email, password, nome, cognome, tipo_utente) VALUES
('giudice.esperto@test.it', 'admin', 'Laura', 'Verdi', 'G'),
('hacker.uno@test.it', 'dev', 'Andrea', 'Neri', 'P'),
('hacker.due@test.it', 'dev', 'Luca', 'Rossi', 'P'),
('hacker.tre@test.it', 'dev', 'Anna', 'Bianchi', 'P'),
('hacker.quattro@test.it', 'dev', 'Sofia', 'Gialli', 'P')
ON CONFLICT (email) DO NOTHING;

-- ==========================================================
-- 2. PIÙ SQUADRE (Per entrambi gli Hackathon)
-- ==========================================================
INSERT INTO public.team (nome_team, data_creazione) VALUES 
('The Coders', '2026-04-20'),       -- Destinata Hackathon 1
('AI Masters', '2026-04-21'),        -- Destinata Hackathon 1
('Cyber Knights', '2026-05-02'),     -- Destinata Hackathon 2
('Shield Team', '2026-05-03');       -- Destinata Hackathon 2

-- ==========================================================
-- 3. ISCRIZIONI E ASSEGNAZIONE TEAM (Hackathon 1 e 2)
-- ==========================================================

-- Iscrizioni per Hackathon 1 (ID 1: AI Revolution)
INSERT INTO public.iscrizione (id_partecipante, id_hackathon, data_iscrizione)
SELECT u.id_utente, 1, '2026-04-22' FROM public.utente u WHERE u.email IN ('hacker.uno@test.it', 'hacker.due@test.it');

-- Iscrizioni per Hackathon 2 (ID 2: Cyber Security)
INSERT INTO public.iscrizione (id_partecipante, id_hackathon, data_iscrizione)
SELECT u.id_utente, 2, '2026-05-04' FROM public.utente u WHERE u.email IN ('hacker.tre@test.it', 'hacker.quattro@test.it');

-- Assegnazione Utenti -> Team
UPDATE public.utente SET id_team = (SELECT id_team FROM public.team WHERE nome_team = 'The Coders' LIMIT 1) WHERE email = 'hacker.uno@test.it';
UPDATE public.utente SET id_team = (SELECT id_team FROM public.team WHERE nome_team = 'AI Masters' LIMIT 1) WHERE email = 'hacker.due@test.it';
UPDATE public.utente SET id_team = (SELECT id_team FROM public.team WHERE nome_team = 'Cyber Knights' LIMIT 1) WHERE email = 'hacker.tre@test.it';
UPDATE public.utente SET id_team = (SELECT id_team FROM public.team WHERE nome_team = 'Shield Team' LIMIT 1) WHERE email = 'hacker.quattro@test.it';

-- ==========================================================
-- 4. DOCUMENTI (Progress Updates)
-- ==========================================================
INSERT INTO public.progress_update (documento, data_caricamento, id_team)
SELECT 'Analisi Dati AI', CURRENT_DATE, id_team FROM public.team WHERE nome_team IN ('The Coders', 'AI Masters');

INSERT INTO public.progress_update (documento, data_caricamento, id_team)
SELECT 'Penetration Test Report', CURRENT_DATE, id_team FROM public.team WHERE nome_team IN ('Cyber Knights', 'Shield Team');

-- ==========================================================
-- 5. VOTAZIONI MASSIVE
-- ==========================================================

-- Voti per Hackathon 1 (Giudice Elena, ID 2)
INSERT INTO public.valutazione (id_giudice, id_team, voto, data_voto)
SELECT 2, id_team, 8, CURRENT_DATE FROM public.team WHERE nome_team = 'The Coders';

INSERT INTO public.valutazione (id_giudice, id_team, voto, data_voto)
SELECT 2, id_team, 7, CURRENT_DATE FROM public.team WHERE nome_team = 'AI Masters';

-- Voti per Hackathon 2 (Nuovo Giudice Laura)
INSERT INTO public.valutazione (id_giudice, id_team, voto, data_voto)
SELECT (SELECT id_utente FROM public.utente WHERE email = 'giudice.esperto@test.it'), id_team, 9, CURRENT_DATE 
FROM public.team WHERE nome_team = 'Cyber Knights';

INSERT INTO public.valutazione (id_giudice, id_team, voto, data_voto)
SELECT (SELECT id_utente FROM public.utente WHERE email = 'giudice.esperto@test.it'), id_team, 10, CURRENT_DATE 
FROM public.team WHERE nome_team = 'Shield Team';

-- ==========================================================
-- 6. COMMENTI
-- ==========================================================
INSERT INTO public.commento (id_update, id_giudice, commento_giudice)
SELECT id_update, 2, 'Lavoro solido ma manca un po di creatività.' 
FROM public.progress_update WHERE documento = 'Analisi Dati AI';

INSERT INTO public.commento (id_update, id_giudice, commento_giudice)
SELECT id_update, (SELECT id_utente FROM public.utente WHERE email = 'giudice.esperto@test.it'), 'Sicurezza di alto livello, ottimo uso dei tool.' 
FROM public.progress_update WHERE documento = 'Penetration Test Report';