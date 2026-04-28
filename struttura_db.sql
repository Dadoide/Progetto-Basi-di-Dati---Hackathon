--TABELLE

-- Table: public.team

-- DROP TABLE IF EXISTS public.team;

CREATE TABLE IF NOT EXISTS public.team
(
    id_team serial NOT NULL,
    nome_team character varying(255) COLLATE pg_catalog."default" NOT NULL,
    data_creazione date NOT NULL,
    CONSTRAINT "TEAM_pkey" PRIMARY KEY (id_team)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.team
    OWNER to postgres;

-- Table: public.utente

-- DROP TABLE IF EXISTS public.utente;
CREATE TABLE IF NOT EXISTS public.utente
(
    id_utente serial NOT NULL,
    email character varying(255) COLLATE pg_catalog."default" NOT NULL,
    password character varying(255) COLLATE pg_catalog."default" NOT NULL,
    nome character varying(255) COLLATE pg_catalog."default" NOT NULL,
    cognome character varying(255) COLLATE pg_catalog."default" NOT NULL,
    tipo_utente "char" NOT NULL,
    id_team integer,
    CONSTRAINT "UTENTE_pkey" PRIMARY KEY (id_utente),
    CONSTRAINT "UTENTE_email_key" UNIQUE (email),
    CONSTRAINT fk_utente_team FOREIGN KEY (id_team)
        REFERENCES public.team (id_team) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE SET NULL,
    CONSTRAINT check_tipo_utente CHECK (tipo_utente = ANY (ARRAY['P'::"char", 'G'::"char", 'O'::"char"]))
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.utente
    OWNER to postgres;

-- Table: public.hackathon

-- DROP TABLE IF EXISTS public.hackathon;
CREATE TABLE IF NOT EXISTS public.hackathon
(
    id_hackathon serial NOT NULL,
    titolo character varying(255) COLLATE pg_catalog."default" NOT NULL,
    sede character varying(255) COLLATE pg_catalog."default" NOT NULL,
    data_inizio date NOT NULL,
    data_fine date NOT NULL,
    max_iscritti integer NOT NULL,
    max_dim_team integer NOT NULL,
    id_organizzatore integer,
    CONSTRAINT "HACKATHON_pkey" PRIMARY KEY (id_hackathon),
    CONSTRAINT fk_hk_organizzatore_utente FOREIGN KEY (id_organizzatore)
        REFERENCES public.utente (id_utente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.hackathon
    OWNER to postgres;

-- Table: public.invito

-- DROP TABLE IF EXISTS public.invito;
CREATE TABLE IF NOT EXISTS public.invito
(
    id_giudice integer NOT NULL,
    id_hackathon integer NOT NULL,
    stato_invito "char" DEFAULT 'I'::"char",
    CONSTRAINT "INVITO_pkey" PRIMARY KEY (id_giudice, id_hackathon),
    CONSTRAINT "INVITO_ID_Giudice_fkey" FOREIGN KEY (id_giudice)
        REFERENCES public.utente (id_utente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT "INVITO_ID_Hackathon_fkey" FOREIGN KEY (id_hackathon)
        REFERENCES public.hackathon (id_hackathon) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT chk_stato_invito CHECK (stato_invito = ANY (ARRAY['I'::"char", 'A'::"char", 'R'::"char"]))
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.invito
    OWNER to postgres;
 -- 'I': Inviato/attesa. | 'A': Accettato. |'R': Rifiutato.

-- Table: public.iscrizione

-- DROP TABLE IF EXISTS public.iscrizione;
CREATE TABLE IF NOT EXISTS public.iscrizione
(
    id_partecipante integer NOT NULL,
    id_hackathon integer NOT NULL,
    data_iscrizione date NOT NULL,
    CONSTRAINT "ISCRIZIONE_pkey" PRIMARY KEY (id_hackathon, id_partecipante),
    CONSTRAINT fk_iscrizione_hackathon FOREIGN KEY (id_hackathon)
        REFERENCES public.hackathon (id_hackathon) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT fk_iscrizione_partecipante_utente FOREIGN KEY (id_partecipante)
        REFERENCES public.utente (id_utente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.iscrizione
    OWNER to postgres;


-- Table: public.pubblicazione_problema

-- DROP TABLE IF EXISTS public.pubblicazione_problema;

CREATE TABLE IF NOT EXISTS public.pubblicazione_problema
(
    id_giudice integer NOT NULL,
    id_hackathon integer NOT NULL,
    descrizione_problema text COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT "PUBBLICAZIONE_PROBLEMA_pkey" PRIMARY KEY (id_giudice, id_hackathon),
    CONSTRAINT fk_pp_giudice_utente FOREIGN KEY (id_giudice)
        REFERENCES public.utente (id_utente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT fk_pp_hackathon FOREIGN KEY (id_hackathon)
        REFERENCES public.hackathon (id_hackathon) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.pubblicazione_problema
    OWNER to postgres;

-- Table: public.valutazione

-- DROP TABLE IF EXISTS public.valutazione;
CREATE TABLE IF NOT EXISTS public.valutazione
(
    id_giudice integer NOT NULL,
    id_team integer NOT NULL,
    voto integer NOT NULL,
    data_voto date NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT "VALUTAZIONE_pkey" PRIMARY KEY (id_giudice, id_team),
    CONSTRAINT fk_valutazione_giudice_utente FOREIGN KEY (id_giudice)
        REFERENCES public.utente (id_utente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT fk_valutazione_team FOREIGN KEY (id_team)
        REFERENCES public.team (id_team) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT chk_voto CHECK (voto >= 0 AND voto <= 10)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.valutazione
    OWNER to postgres;

-- Table: public.progress_update

-- DROP TABLE IF EXISTS public.progress_update;
CREATE TABLE IF NOT EXISTS public.progress_update
(
    id_update serial NOT NULL,
    documento text COLLATE pg_catalog."default" NOT NULL,
    data_caricamento date NOT NULL,
    id_team integer NOT NULL,
    CONSTRAINT "PROGRESS_UPDATE_pkey" PRIMARY KEY (id_update),
    CONSTRAINT fk_update_team FOREIGN KEY (id_team)
        REFERENCES public.team (id_team) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.progress_update
    OWNER to postgres;

-- Table: public.commento

-- DROP TABLE IF EXISTS public.commento;

CREATE TABLE IF NOT EXISTS public.commento
(
    id_update integer NOT NULL,
    id_giudice integer NOT NULL,
    commento_giudice text COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT "COMMENTO_pkey" PRIMARY KEY (id_update, id_giudice),
    CONSTRAINT fk_commento_giudice_utente FOREIGN KEY (id_giudice)
        REFERENCES public.utente (id_utente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT fk_commento_update FOREIGN KEY (id_update)
        REFERENCES public.progress_update (id_update) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.commento
    OWNER to postgres;


-- Table: public.richiesta_adesione

-- DROP TABLE IF EXISTS public.richiesta_adesione;
CREATE TABLE IF NOT EXISTS public.richiesta_adesione
(
    id_mittente integer NOT NULL,
    id_destinatario integer NOT NULL,
    id_team integer NOT NULL,
    messaggio_motivazionale text COLLATE pg_catalog."default",
    stato_richiesta character varying(9) COLLATE pg_catalog."default" DEFAULT 'Attesa'::character varying,
    CONSTRAINT "RICHIESTA_ADESIONE_pkey" PRIMARY KEY (id_mittente, id_destinatario, id_team),
    CONSTRAINT fk_richiesta_adesione_team FOREIGN KEY (id_team)
        REFERENCES public.team (id_team) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT fk_richiesta_destinatario_utente FOREIGN KEY (id_destinatario)
        REFERENCES public.utente (id_utente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT fk_richiesta_mittente_utente FOREIGN KEY (id_mittente)
        REFERENCES public.utente (id_utente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT chk_mittente_diverso_destinatario CHECK (id_mittente <> id_destinatario),
    CONSTRAINT chk_richiesta CHECK (stato_richiesta::text = ANY (ARRAY['Attesa'::character varying, 'Accettata'::character varying, 'Rifiutata'::character varying]::text[]))
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.richiesta_adesione
    OWNER to postgres;





--trigger

1) TRG_Chiusura_Iscrizioni	
-- FUNCTION: public.controlla_chiusura_iscrizioni()

-- DROP FUNCTION IF EXISTS public.controlla_chiusura_iscrizioni();
CREATE OR REPLACE FUNCTION controlla_chiusura_iscrizioni()
RETURNS TRIGGER AS $$

DECLARE
    v_data_inizio DATE;
    v_data_limite DATE;

BEGIN
-- 1. Leggo la data di inizio dalla tabella hackathon
    SELECT data_inizio INTO v_data_inizio
    FROM public.hackathon
    WHERE id_hackathon = NEW.id_hackathon;
-- 2. Calcolo la deadline
    v_data_limite := v_data_inizio - INTERVAL '2 days';
-- 3. Il Controllo
    IF NEW.data_iscrizione > v_data_limite THEN
        RAISE EXCEPTION 'Iscrizioni chiuse. Il termine ultimo era il %', v_data_limite;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.controlla_chiusura_iscrizioni()
    OWNER TO postgres;

-- Trigger: trg_chiusura_iscrizioni

-- DROP TRIGGER IF EXISTS trg_chiusura_iscrizioni ON public.iscrizione;
CREATE TRIGGER trg_chiusura_iscrizioni
BEFORE INSERT ON public.iscrizione
FOR EACH ROW
EXECUTE FUNCTION controlla_chiusura_iscrizioni();


-- FUNCTION: public.controlla_max_iscritti()

-- DROP FUNCTION IF EXISTS public.controlla_max_iscritti();
2) TRG_Max_Iscritti
CREATE OR REPLACE FUNCTION controlla_max_iscritti()
RETURNS TRIGGER AS $$
DECLARE
    v_limite_massimo INTEGER;
    v_iscritti_attuali INTEGER;
BEGIN
    -- 1. Recupero il limite massimo impostato per quell'hackathon
    SELECT max_iscritti INTO v_limite_massimo
    FROM public.hackathon
    WHERE id_hackathon = NEW.id_hackathon;

    -- 2. Conto quanti sono già iscritti a questo specifico hackathon
    SELECT COUNT(*) INTO v_iscritti_attuali
    FROM public.iscrizione
    WHERE id_hackathon = NEW.id_hackathon;

    -- 3. Confronto i dati
    IF v_iscritti_attuali >= v_limite_massimo THEN
        RAISE EXCEPTION 'Posti esauriti! L''hackathon ha già raggiunto il limite di % iscritti.', v_limite_massimo;
    END IF;

    -- 4. Se c'è posto, restituisco NEW e l'inserimento procede
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.controlla_max_iscritti()
    OWNER TO postgres;

-- Trigger: trg_verifica_capacita

-- DROP TRIGGER IF EXISTS trg_verifica_capacita ON public.iscrizione;
CREATE TRIGGER trg_verifica_capacita
BEFORE INSERT ON public.iscrizione
FOR EACH ROW
EXECUTE FUNCTION controlla_max_iscritti();


-- FUNCTION: public.controlla_iscrizione_preliminare()

-- DROP FUNCTION IF EXISTS public.controlla_iscrizione_preliminare();
3) TRG_Blocco_Team_Definitivi
Pezzo A: Controllo Iscrizione Obbligatoria
CREATE OR REPLACE FUNCTION controlla_iscrizione_preliminare()
RETURNS TRIGGER AS $$
BEGIN
    -- Se l'utente sta cercando di entrare in un team
    IF NEW.id_team IS NOT NULL THEN
        -- Verifichiamo se esiste l'iscrizione
        IF NOT EXISTS (
            SELECT 1 FROM public.iscrizione 
            WHERE id_partecipante = NEW.id_utente
        ) THEN
            RAISE EXCEPTION 'Accesso negato: Devi iscriverti all''Hackathon prima di poter far parte di un team.';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


ALTER FUNCTION public.controlla_iscrizione_preliminare()
    OWNER TO postgres;

-- Trigger: trg_iscrizione_obbligatoria

-- DROP TRIGGER IF EXISTS trg_iscrizione_obbligatoria ON public.utente;
CREATE TRIGGER trg_iscrizione_obbligatoria
BEFORE UPDATE ON public.utente
FOR EACH ROW
EXECUTE FUNCTION controlla_iscrizione_preliminare();

Pezzo B: TRG_Blocco_Team_Definitivi

-- FUNCTION: public.blocca_team_alla_scadenza()

-- DROP FUNCTION IF EXISTS public.blocca_team_alla_scadenza();

CREATE OR REPLACE FUNCTION blocca_team_alla_scadenza()
RETURNS TRIGGER AS $$
DECLARE
    v_data_inizio DATE;
    v_data_limite DATE;
BEGIN
    -- Controlliamo se c'è un cambio di team
    IF (OLD.id_team IS DISTINCT FROM NEW.id_team) THEN
        
        -- Risaliamo alla data dell'hackathon tramite l'iscrizione
        SELECT h.data_inizio INTO v_data_inizio
        FROM public.iscrizione i
        JOIN public.hackathon h ON i.id_hackathon = h.id_hackathon
        WHERE i.id_partecipante = NEW.id_utente
        LIMIT 1;

        IF v_data_inizio IS NOT NULL THEN
            v_data_limite := v_data_inizio - INTERVAL '2 days';
            
            -- Se oggi è oltre la data limite, blocchiamo
            IF CURRENT_DATE > v_data_limite THEN
                RAISE EXCEPTION 'Impossibile modificare il team: la formazione squadre è chiusa dal %.', v_data_limite;
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.blocca_team_alla_scadenza()
    OWNER TO postgres;

-- Trigger: trg_blocco_team_definitivi

-- DROP TRIGGER IF EXISTS trg_blocco_team_definitivi ON public.utente;
CREATE TRIGGER trg_blocco_team_definitivi
BEFORE UPDATE ON public.utente
FOR EACH ROW
EXECUTE FUNCTION blocca_team_alla_scadenza();

4) TRG_Controllo_Capienza_Team

-- FUNCTION: public.controlla_capienza_team()

-- DROP FUNCTION IF EXISTS public.controlla_capienza_team();
CREATE OR REPLACE FUNCTION controlla_capienza_team()
RETURNS TRIGGER AS $$
DECLARE
    v_max_membri INTEGER;
    v_membri_attuali INTEGER;
    v_id_hackathon INTEGER;
BEGIN
    -- 1. Se l'utente sta uscendo da un team o non ne sta inserendo uno, usciamo
    IF NEW.id_team IS NULL THEN
        RETURN NEW;
    END IF;

    -- 2. Troviamo a quale Hackathon è iscritto l'utente che si sta spostando
    -- Sappiamo che esiste per via del Trigger 3
    SELECT id_hackathon INTO v_id_hackathon
    FROM public.iscrizione
    WHERE id_partecipante = NEW.id_utente;

    -- 3. Se l'utente è iscritto a un hackathon, procediamo
    IF v_id_hackathon IS NOT NULL THEN
        
        -- Prendiamo il limite massimo di quell'Hackathon
        SELECT max_dim_team INTO v_max_membri
        FROM public.hackathon
        WHERE id_hackathon = v_id_hackathon;

        -- Contiamo quanti sono già nel team 
        SELECT COUNT(*) INTO v_membri_attuali
        FROM public.utente
        WHERE id_team = NEW.id_team;

        -- 4. Confronto: se il team ha già raggiunto il limite, blocchiamo
        IF v_membri_attuali >= v_max_membri THEN
            RAISE EXCEPTION 'Errore: Il team selezionato ha già raggiunto il limite massimo di % partecipanti.', v_max_membri;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.controlla_capienza_team()
    OWNER TO postgres;

-- Trigger: trg_capienza_team

-- DROP TRIGGER IF EXISTS trg_capienza_team ON public.utente;
CREATE TRIGGER trg_capienza_team
BEFORE UPDATE ON public.utente
FOR EACH ROW
EXECUTE FUNCTION controlla_capienza_team();


5) TRG_Invio_Richiesta_Valida
-- FUNCTION: public.controlla_invio_richiesta()

-- DROP FUNCTION IF EXISTS public.controlla_invio_richiesta();

CREATE OR REPLACE FUNCTION controlla_invio_richiesta()
RETURNS TRIGGER AS $$
DECLARE
    v_id_team_destinatario INTEGER;
    v_max_dim INTEGER;
    v_membri_attuali INTEGER;
    v_id_h INTEGER;
BEGIN
    -- 1. Troviamo il team di chi riceve la richiesta
    SELECT id_team INTO v_id_team_destinatario
    FROM public.utente
    WHERE id_utente = NEW.id_destinatario;

    -- Se il destinatario non ha un team, la richiesta non è valida 
    -- (perché non ci si può unire a un team che non esiste ancora)
    IF v_id_team_destinatario IS NULL THEN
        RAISE EXCEPTION 'Il destinatario non appartiene a un team. Deve prima crearne uno.';
    END IF;

    -- 2. Recuperiamo il limite massimo dell'hackathon del destinatario
    SELECT h.max_dim_team, i.id_hackathon 
    INTO v_max_dim, v_id_h
    FROM public.iscrizione i
    JOIN public.hackathon h ON i.id_hackathon = h.id_hackathon
    WHERE i.id_partecipante = NEW.id_destinatario
    LIMIT 1;

    -- 3. Contiamo quanti sono già nel team del destinatario
    SELECT COUNT(*) INTO v_membri_attuali
    FROM public.utente
    WHERE id_team = v_id_team_destinatario;

    -- 4. Confronto finale
    IF v_membri_attuali >= v_max_dim THEN
        RAISE EXCEPTION 'Invio fallito: il team del destinatario ha già raggiunto il limite di % membri.', v_max_dim;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.controlla_invio_richiesta()
    OWNER TO postgres;

-- Trigger: trg_validazione_richiesta

-- DROP TRIGGER IF EXISTS trg_validazione_richiesta ON public.richiesta_adesione;
CREATE TRIGGER trg_validazione_richiesta
BEFORE INSERT ON public.richiesta_adesione
FOR EACH ROW
EXECUTE FUNCTION controlla_invio_richiesta();


6) TRG_Accettazione_Adesione (L''automazione)
-- FUNCTION: public.sposta_utente_in_team()

-- DROP FUNCTION IF EXISTS public.sposta_utente_in_team();
CREATE OR REPLACE FUNCTION sposta_utente_in_team()
RETURNS TRIGGER AS $$
BEGIN
    -- 1. Verifichiamo che lo stato sia passato da 'Attesa' a 'Accettata'
    IF NEW.stato_richiesta = 'Accettata' AND OLD.stato_richiesta = 'Attesa' THEN
        
        -- 2. Aggiorniamo la tabella utente
        -- Impostiamo il team del mittente uguale a quello della richiesta
        UPDATE public.utente
        SET id_team = NEW.id_team
        WHERE id_utente = NEW.id_mittente;

        -- Nota: In un sistema reale, qui potremmo anche aggiungere un messaggio
        -- di log o una notifica per l'utente spostato.
        
    END IF;

    -- 3. Restituiamo NEW per confermare l'aggiornamento della richiesta stessa
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.sposta_utente_in_team()
    OWNER TO postgres;

-- Trigger: trg_trasferimento_team

-- DROP TRIGGER IF EXISTS trg_trasferimento_team ON public.richiesta_adesione;
CREATE TRIGGER trg_trasferimento_team
AFTER UPDATE OF stato_richiesta ON public.richiesta_adesione
FOR EACH ROW
EXECUTE FUNCTION sposta_utente_in_team();

7) TRG_Timing_Problema

-- FUNCTION: public.controlla_inizio_pubblicazione()

-- DROP FUNCTION IF EXISTS public.controlla_inizio_pubblicazione();
CREATE OR REPLACE FUNCTION controlla_inizio_pubblicazione()
RETURNS TRIGGER AS $$
DECLARE
    v_data_inizio DATE;
    v_data_fine DATE;
BEGIN
    -- 1. Recuperiamo le date dell'hackathon
    SELECT data_inizio, data_fine 
    INTO v_data_inizio, v_data_fine
    FROM public.hackathon
    WHERE id_hackathon = NEW.id_hackathon;

    -- 2. Controllo: Non si può pubblicare prima dell'inizio
    IF CURRENT_DATE < v_data_inizio THEN
        RAISE EXCEPTION 'Accesso negato: L''evento inizia il %. Non puoi pubblicare problemi ora.', v_data_inizio;
    END IF;

    -- 3. Controllo: Non si può pubblicare dopo la fine
    IF CURRENT_DATE > v_data_fine THEN
        RAISE EXCEPTION 'Accesso negato: L''evento è terminato il %. La pubblicazione è chiusa.', v_data_fine;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.controlla_inizio_pubblicazione()
    OWNER TO postgres;

-- Trigger: trg_timing_problema

-- DROP TRIGGER IF EXISTS trg_timing_problema ON public.pubblicazione_problema;

CREATE TRIGGER trg_timing_problema
BEFORE INSERT ON public.pubblicazione_problema
FOR EACH ROW
EXECUTE FUNCTION controlla_inizio_pubblicazione();


8) TRG_Timing_Valutazione

-- FUNCTION: public.controlla_fine_valutazione()

-- DROP FUNCTION IF EXISTS public.controlla_fine_valutazione();
CREATE OR REPLACE FUNCTION controlla_fine_valutazione()
RETURNS TRIGGER AS $$
DECLARE
    v_data_fine DATE;
BEGIN
    -- 1. Risaliamo alla data di fine dell'evento tramite il team che riceve il voto
    -- Facciamo una JOIN tra hackathon, iscrizione e utente
    SELECT h.data_fine INTO v_data_fine
    FROM public.hackathon h
    JOIN public.iscrizione i ON h.id_hackathon = i.id_hackathon
    JOIN public.utente u ON i.id_partecipante = u.id_utente
    WHERE u.id_team = NEW.id_team
    LIMIT 1;

    -- 2. Se non troviamo la data, per sicurezza blocchiamo
    IF v_data_fine IS NULL THEN
        RAISE EXCEPTION 'Errore: Impossibile determinare la data di fine per l''evento di questo team.';
    END IF;

    -- 3. Verifichiamo se l'hackathon è ancora in corso
    -- (Si può votare solo dal giorno SUCCESSIVO alla fine)
    IF CURRENT_DATE <= v_data_fine THEN
        RAISE EXCEPTION 'Accesso negato: Le valutazioni possono essere inserite solo dopo la conclusione dell''evento (termina il %).', v_data_fine;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.controlla_fine_valutazione()
    OWNER TO postgres;

-- Trigger: trg_timing_valutazione

-- DROP TRIGGER IF EXISTS trg_timing_valutazione ON public.valutazione;
CREATE TRIGGER trg_timing_valutazione
BEFORE INSERT ON public.valutazione
FOR EACH ROW
EXECUTE FUNCTION controlla_fine_valutazione();


9) TRG_Ruoli_Team

-- FUNCTION: public.controlla_coerenza_ruolo_team()

-- DROP FUNCTION IF EXISTS public.controlla_coerenza_ruolo_team();
CREATE OR REPLACE FUNCTION controlla_coerenza_ruolo_team()
RETURNS TRIGGER AS $$
BEGIN
    -- Se l'id_team non è vuoto (l'utente è in un team)
    -- MA il ruolo non è quello di Partecipante ('P')
    IF NEW.id_team IS NOT NULL AND NEW.tipo_utente <> 'P' THEN
        
        IF NEW.tipo_utente = 'G' THEN
            RAISE EXCEPTION 'Errore: Un Giudice non può far parte di un team.';
        ELSIF NEW.tipo_utente = 'O' THEN
            RAISE EXCEPTION 'Errore: Un Organizzatore non può partecipare alla gara in un team.';
        ELSE
            RAISE EXCEPTION 'Errore: Solo i Partecipanti possono essere assegnati a un team.';
        END IF;
        
    END IF;

    -- Se tutto è coerente, procedi
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.controlla_coerenza_ruolo_team()
    OWNER TO postgres;

-- Trigger: trg_ruoli_team

-- DROP TRIGGER IF EXISTS trg_ruoli_team ON public.utente;
CREATE TRIGGER trg_ruoli_team
BEFORE INSERT OR UPDATE OF id_team, tipo_utente ON public.utente
FOR EACH ROW
EXECUTE FUNCTION controlla_coerenza_ruolo_team();


10) TRG_Iscrizione_Solo_Partecipanti

-- FUNCTION: public.verifica_ruolo_iscrizione()

-- DROP FUNCTION IF EXISTS public.verifica_ruolo_iscrizione();
CREATE OR REPLACE FUNCTION verifica_ruolo_iscrizione()
RETURNS TRIGGER AS $$
DECLARE
    v_tipo_utente CHAR(1);
BEGIN
    -- 1. Recuperiamo il tipo di utente dalla tabella utente
    SELECT tipo_utente INTO v_tipo_utente
    FROM public.utente
    WHERE id_utente = NEW.id_partecipante;

    -- 2. Se l'utente non è un Partecipante ('P'), lanciamo l'errore
    IF v_tipo_utente <> 'P' THEN
        RAISE EXCEPTION 'Errore di sistema: Solo gli utenti con ruolo "Partecipante" possono iscriversi a un Hackathon.';
    END IF;

    -- 3. Se è un partecipante, l'iscrizione procede
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.verifica_ruolo_iscrizione()
    OWNER TO postgres;

-- Trigger: trg_iscrizione_solo_partecipanti

-- DROP TRIGGER IF EXISTS trg_iscrizione_solo_partecipanti ON public.iscrizione;
CREATE TRIGGER trg_iscrizione_solo_partecipanti
BEFORE INSERT ON public.iscrizione
FOR EACH ROW
EXECUTE FUNCTION verifica_ruolo_iscrizione();


11) TRG_Giudice_Autorizzato

-- FUNCTION: public.verifica_autorizzazione_voto()

-- DROP FUNCTION IF EXISTS public.verifica_autorizzazione_voto();
CREATE OR REPLACE FUNCTION verifica_autorizzazione_voto()
RETURNS TRIGGER AS $$
DECLARE
    v_id_hackathon_team INTEGER;
    v_autorizzato BOOLEAN;
BEGIN
    -- 1. Risaliamo all'Hackathon di riferimento per il team votato
    SELECT i.id_hackathon INTO v_id_hackathon_team
    FROM public.iscrizione i
    JOIN public.utente u ON i.id_partecipante = u.id_utente
    WHERE u.id_team = NEW.id_team
    LIMIT 1;

    -- Controllo di sicurezza: se il team non è iscritto a nessun hackathon
    IF v_id_hackathon_team IS NULL THEN
        RAISE EXCEPTION 'Errore: Il team selezionato non risulta iscritto a nessun Hackathon.';
    END IF;

    -- 2. Controlliamo se il giudice ha un invito accettato per quell'evento
    SELECT EXISTS (
        SELECT 1 FROM public.invito
        WHERE id_giudice = NEW.id_giudice 
          AND id_hackathon = v_id_hackathon_team
          AND stato_invito = 'A'
    ) INTO v_autorizzato;

    -- 3. Se non è autorizzato, blocchiamo il voto
    IF NOT v_autorizzato THEN
        RAISE EXCEPTION 'Accesso negato: Non sei autorizzato a valutare questo team perché non hai accettato l''invito per questo Hackathon.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.verifica_autorizzazione_voto()
    OWNER TO postgres;

-- Trigger: trg_giudice_autorizzato

-- DROP TRIGGER IF EXISTS trg_giudice_autorizzato ON public.valutazione;
CREATE TRIGGER trg_giudice_autorizzato
BEFORE INSERT ON public.valutazione
FOR EACH ROW
EXECUTE FUNCTION verifica_autorizzazione_voto();

12) TRG_Commento_Coerente

-- FUNCTION: public.verifica_commento_autorizzato()

-- DROP FUNCTION IF EXISTS public.verifica_commento_autorizzato();
CREATE OR REPLACE FUNCTION verifica_commento_autorizzato()
RETURNS TRIGGER AS $$
DECLARE
    v_id_h_team INTEGER;
BEGIN
    -- 1. Risaliamo all'ID dell'Hackathon associato all'update che si vuole commentare
    SELECT i.id_hackathon INTO v_id_h_team
    FROM public.progress_update pu
    JOIN public.utente u ON pu.id_team = u.id_team
    JOIN public.iscrizione i ON u.id_utente = i.id_partecipante
    WHERE pu.id_update = NEW.id_update
    LIMIT 1;

    -- Se non troviamo l'hackathon
    IF v_id_h_team IS NULL THEN
        RAISE EXCEPTION 'Errore: Impossibile risalire all''Hackathon di riferimento per questo update.';
    END IF;

    -- 2. Verifichiamo se il giudice ha un invito accettato per quell'evento specifico
    IF NOT EXISTS (
        SELECT 1 FROM public.invito
        WHERE id_giudice = NEW.id_giudice 
          AND id_hackathon = v_id_h_team
          AND stato_invito = 'A'
    ) THEN
        RAISE EXCEPTION 'Accesso negato: Non sei autorizzato a commentare questo update. Non risulti come giudice ufficiale per questo Hackathon.';
    END IF;

-- 3. Se il controllo passa, il commento viene salvato
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.verifica_commento_autorizzato()
    OWNER TO postgres;

-- Trigger: trg_commento_coerente

-- DROP TRIGGER IF EXISTS trg_commento_coerente ON public.commento;
CREATE TRIGGER trg_commento_coerente
BEFORE INSERT ON public.commento
FOR EACH ROW
EXECUTE FUNCTION verifica_commento_autorizzato();

13) TRG_Coesione_Team_Hackathon
-- FUNCTION: public.verifica_coesione_team()

-- DROP FUNCTION IF EXISTS public.verifica_coesione_team();

CREATE OR REPLACE FUNCTION verifica_coesione_team()
RETURNS TRIGGER AS $$
DECLARE
    v_h_utente INTEGER;
    v_h_team INTEGER;
BEGIN
    -- 1. Troviamo l'ID dell'hackathon a cui è iscritto l'utente
    SELECT id_hackathon INTO v_h_utente 
    FROM public.iscrizione 
    WHERE id_partecipante = NEW.id_utente;

    -- 2. Troviamo l'ID dell'hackathon a cui sono iscritti i membri attuali del team
    -- Usiamo LIMIT 1 perché se il team è coeso, tutti i membri hanno lo stesso id_hackathon
    SELECT i.id_hackathon INTO v_h_team
    FROM public.utente u
    JOIN public.iscrizione i ON u.id_utente = i.id_partecipante
    WHERE u.id_team = NEW.id_team
    LIMIT 1;

    -- 3. Se il team non è vuoto e l'evento è diverso, blocchiamo tutto
    IF v_h_team IS NOT NULL AND v_h_utente <> v_h_team THEN
        RAISE EXCEPTION 'Errore di coesione: Non puoi unirti a questo team perché partecipa a un Hackathon diverso dal tuo.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

ALTER FUNCTION public.verifica_coesione_team()
    OWNER TO postgres;

-- Trigger: trg_coesione_team_hackathon

-- DROP TRIGGER IF EXISTS trg_coesione_team_hackathon ON public.utente;
CREATE TRIGGER trg_coesione_team_hackathon
BEFORE UPDATE OF id_team ON public.utente
FOR EACH ROW
EXECUTE FUNCTION verifica_coesione_team();


-- View: public.vista_medie_team

-- DROP VIEW public.vista_medie_team;

CREATE OR REPLACE VIEW public.vista_medie_team
 AS
 SELECT t.id_team,
    t.nome_team,
    i.id_hackathon,
    avg(v.voto) AS media_voti
   FROM team t
     JOIN valutazione v ON t.id_team = v.id_team
     JOIN utente u ON t.id_team = u.id_team
     JOIN iscrizione i ON u.id_utente = i.id_partecipante
  GROUP BY t.id_team, t.nome_team, i.id_hackathon;


-- FUNCTION: public.genera_classifica(integer)

-- DROP FUNCTION IF EXISTS public.genera_classifica(integer);

CREATE OR REPLACE FUNCTION public.genera_classifica(
    p_id_hackathon integer)
    RETURNS TABLE(squadra character varying, punteggio numeric) 
    LANGUAGE 'plpgsql'
 
AS $BODY$
BEGIN
    RETURN QUERY
    SELECT 
        nome_team, 
        media_voti
    FROM vista_medie_team
    WHERE id_hackathon = p_id_hackathon
    ORDER BY media_voti DESC;
END;
$BODY$;

ALTER FUNCTION public.genera_classifica(integer)
    OWNER TO postgres;
