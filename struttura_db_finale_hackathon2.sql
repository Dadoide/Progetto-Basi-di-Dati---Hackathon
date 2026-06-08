-- Table: public.organizzatore

-- DROP TABLE IF EXISTS public.organizzatore;

CREATE TABLE IF NOT EXISTS public.organizzatore
(
    id_organizzatore SERIAL NOT NULL,
    email character varying(255) COLLATE pg_catalog."default" NOT NULL,
    password character varying(255) COLLATE pg_catalog."default" NOT NULL,
    nome character varying(100) COLLATE pg_catalog."default" NOT NULL,
    cognome character varying(100) COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT organizzatore_pk PRIMARY KEY (id_organizzatore),
    CONSTRAINT organizzatore_unique_email UNIQUE (email)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.organizzatore
    OWNER to postgres;



-- Table: public.giudice

-- DROP TABLE IF EXISTS public.giudice;

CREATE TABLE IF NOT EXISTS public.giudice
(
    id_giudice SERIAL NOT NULL,
    email character varying(255) COLLATE pg_catalog."default" NOT NULL,
    password character varying(255) COLLATE pg_catalog."default" NOT NULL,
    nome character varying(100) COLLATE pg_catalog."default" NOT NULL,
    cognome character varying(100) COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT giudice_pk PRIMARY KEY (id_giudice),
    CONSTRAINT giudice_unique_email UNIQUE (email)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.giudice
    OWNER to postgres;



-- Table: public.hackathon

-- DROP TABLE IF EXISTS public.hackathon;

CREATE TABLE IF NOT EXISTS public.hackathon
(
    id_hackathon SERIAL NOT NULL,
    titolo character varying(255) COLLATE pg_catalog."default" NOT NULL,
    sede character varying(255) COLLATE pg_catalog."default" NOT NULL,
    data_inizio date NOT NULL,
    data_fine date NOT NULL,
    max_iscritti integer NOT NULL,
    max_dim_team integer NOT NULL,
    id_organizzatore integer NOT NULL,
    CONSTRAINT hackathon_pk PRIMARY KEY (id_hackathon),
    CONSTRAINT hackathon_fk_organizzatore FOREIGN KEY (id_organizzatore)
        REFERENCES public.organizzatore (id_organizzatore) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.hackathon
    OWNER to postgres;



-- Table: public.team

-- DROP TABLE IF EXISTS public.team;

CREATE TABLE IF NOT EXISTS public.team
(
    id_team SERIAL NOT NULL,
    nome_team character varying(100) COLLATE pg_catalog."default" NOT NULL,
    data_creazione date NOT NULL,
    id_hackathon integer NOT NULL,
    CONSTRAINT team_pk PRIMARY KEY (id_team),
    CONSTRAINT team_fk_hackathon FOREIGN KEY (id_hackathon)
        REFERENCES public.hackathon (id_hackathon) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.team
    OWNER to postgres;



-- Table: public.partecipante

-- DROP TABLE IF EXISTS public.partecipante;

CREATE TABLE IF NOT EXISTS public.partecipante
(
    id_partecipante SERIAL NOT NULL,
    email character varying(255) COLLATE pg_catalog."default" NOT NULL,
    password character varying(255) COLLATE pg_catalog."default" NOT NULL,
    nome character varying(100) COLLATE pg_catalog."default" NOT NULL,
    cognome character varying(100) COLLATE pg_catalog."default" NOT NULL,
    id_team integer,
    CONSTRAINT partecipante_pkey PRIMARY KEY (id_partecipante),
    CONSTRAINT partecipante_unique_email UNIQUE (email),
    CONSTRAINT partecipante_fk_team FOREIGN KEY (id_team)
        REFERENCES public.team (id_team) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE SET NULL
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.partecipante
    OWNER to postgres;



-- Table: public.problema

-- DROP TABLE IF EXISTS public.problema;

CREATE TABLE IF NOT EXISTS public.problema
(
    id_problema SERIAL NOT NULL,
    descrizione text COLLATE pg_catalog."default" NOT NULL,
    id_hackathon integer NOT NULL,
    CONSTRAINT problema_pkey PRIMARY KEY (id_problema),
    CONSTRAINT problema_unique_hackathon UNIQUE (id_hackathon),
    CONSTRAINT problema_fk_hackathon FOREIGN KEY (id_hackathon)
        REFERENCES public.hackathon (id_hackathon) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.problema
    OWNER to postgres;



-- Table: public.progress_update

-- DROP TABLE IF EXISTS public.progress_update;

CREATE TABLE IF NOT EXISTS public.progress_update
(
    id_update SERIAL NOT NULL,
    documento text COLLATE pg_catalog."default" NOT NULL,
    data_caricamento date DEFAULT CURRENT_DATE,
    id_team integer NOT NULL,
    CONSTRAINT progress_update_pk PRIMARY KEY (id_update),
    CONSTRAINT progress_update_fk_team FOREIGN KEY (id_team)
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
    id_commento SERIAL NOT NULL,
    testo_commento text COLLATE pg_catalog."default" NOT NULL,
    data_commento date NOT NULL DEFAULT CURRENT_DATE,
    id_giudice integer NOT NULL,
    id_update integer NOT NULL,
    CONSTRAINT commento_pkey PRIMARY KEY (id_commento),
    CONSTRAINT commento_fk_giudice FOREIGN KEY (id_giudice)
        REFERENCES public.giudice (id_giudice) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT commento_fk_update FOREIGN KEY (id_update)
        REFERENCES public.progress_update (id_update) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.commento
    OWNER to postgres;



-- Table: public.iscrizione

-- DROP TABLE IF EXISTS public.iscrizione;

CREATE TABLE IF NOT EXISTS public.iscrizione
(
    id_hackathon integer NOT NULL,
    id_partecipante integer NOT NULL,
    data_iscrizione date NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT iscrizione_pk PRIMARY KEY (id_hackathon, id_partecipante),
    CONSTRAINT iscrizione_fk_hackathon FOREIGN KEY (id_hackathon)
        REFERENCES public.hackathon (id_hackathon) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT iscrizione_fk_partecipante FOREIGN KEY (id_partecipante)
        REFERENCES public.partecipante (id_partecipante) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.iscrizione
    OWNER to postgres;



-- Table: public.richiesta_adesione

-- DROP TABLE IF EXISTS public.richiesta_adesione;

CREATE TABLE IF NOT EXISTS public.richiesta_adesione
(
    id_team integer NOT NULL,
    id_partecipante integer NOT NULL,
    messaggio_motivazionale text COLLATE pg_catalog."default",
    stato_richiesta character varying(9) COLLATE pg_catalog."default" NOT NULL DEFAULT 'inviata'::character varying,
    CONSTRAINT richiesta_adesione_pk PRIMARY KEY (id_team, id_partecipante),
    CONSTRAINT richiesta_adesione_fk_partecipante FOREIGN KEY (id_partecipante)
        REFERENCES public.partecipante (id_partecipante) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT richiesta_adesione_fk_team FOREIGN KEY (id_team)
        REFERENCES public.team (id_team) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT richiesta_adesione_chk_stato_richiesta CHECK (stato_richiesta::text = ANY (ARRAY['inviata'::character varying, 'accettata'::character varying, 'rifiutata'::character varying]::text[]))
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.richiesta_adesione
    OWNER to postgres;



-- Table: public.valutazione

-- DROP TABLE IF EXISTS public.valutazione;

CREATE TABLE IF NOT EXISTS public.valutazione
(
    id_giudice integer NOT NULL,
    id_team integer NOT NULL,
    voto integer NOT NULL,
    data_voto date NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT valutazione_pk PRIMARY KEY (id_giudice, id_team),
    CONSTRAINT valutazione_fk_giudice FOREIGN KEY (id_giudice)
        REFERENCES public.giudice (id_giudice) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT valutazione_fk_team FOREIGN KEY (id_team)
        REFERENCES public.team (id_team) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT valutazione_chk_voto CHECK (voto >= 0 AND voto <= 10)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.valutazione
    OWNER to postgres;



-- Table: public.invito

-- DROP TABLE IF EXISTS public.invito;

CREATE TABLE IF NOT EXISTS public.invito
(
    id_giudice integer NOT NULL,
    id_hackathon integer NOT NULL,
    stato_invito character varying(9) COLLATE pg_catalog."default" NOT NULL DEFAULT 'inviato'::character varying,
    data_invito date NOT NULL DEFAULT CURRENT_DATE,
    id_organizzatore integer NOT NULL,
    id_invito SERIAL NOT NULL,
    CONSTRAINT invito_pk PRIMARY KEY (id_invito),
    CONSTRAINT invito_fk_giudice FOREIGN KEY (id_giudice)
        REFERENCES public.giudice (id_giudice) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT invito_fk_hackathon FOREIGN KEY (id_hackathon)
        REFERENCES public.hackathon (id_hackathon) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT invito_fk_organizzatore FOREIGN KEY (id_organizzatore)
        REFERENCES public.organizzatore (id_organizzatore) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT invito_chk_stato_invito CHECK (stato_invito::text = ANY (ARRAY['inviato'::character varying, 'accettato'::character varying, 'rifiutato'::character varying]::text[]))
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.invito
    OWNER to postgres;



-- Table: public.pubblica

-- DROP TABLE IF EXISTS public.pubblica;

CREATE TABLE IF NOT EXISTS public.pubblica
(
    id_giudice integer NOT NULL,
    id_problema integer NOT NULL,
    CONSTRAINT pubblica_pk PRIMARY KEY (id_giudice, id_problema),
    CONSTRAINT pubblica_fk_giudice FOREIGN KEY (id_giudice)
        REFERENCES public.giudice (id_giudice) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT pubblica_fk_problema FOREIGN KEY (id_problema)
        REFERENCES public.problema (id_problema) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.pubblica
    OWNER to postgres;



1) -- TRIGGER:

--1.	TRG_Chiusura_Iscrizioni 
CREATE OR REPLACE FUNCTION public.fn_check_chiusura_iscrizioni()
RETURNS TRIGGER AS $$
DECLARE
    data_inizio_evento DATE;
BEGIN
    -- Recuperiamo la data di inizio dell'hackathon specifico 
    -- usando l'id_hackathon contenuto nella riga che si sta tentando di inserire (NEW)
    SELECT data_inizio INTO data_inizio_evento
    FROM public.hackathon
    WHERE id_hackathon = NEW.id_hackathon;

    -- Logica di controllo:
    -- Verifichiamo se la data attuale (CURRENT_DATE) ha superato la deadline.
    -- La deadline è: data_inizio - 2 giorni.
    IF (CURRENT_DATE > (data_inizio_evento - INTERVAL '2 days')) THEN
        -- Se la condizione è vera, blocchiamo l'operazione con un errore.
        RAISE EXCEPTION 'Impossibile iscriversi: le registrazioni per questo hackathon sono chiuse (scadenza: 2 giorni prima del %)', data_inizio_evento;
    END IF;

    -- Se il controllo passa, permettiamo l'inserimento restituendo la riga NEW
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Creazione del trigger sulla tabella iscrizione
-- Si attiva BEFORE INSERT perché dobbiamo validare il dato PRIMA che venga scritto sul disco.
CREATE TRIGGER trg_chiusura_iscrizioni
BEFORE INSERT ON public.iscrizione
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_chiusura_iscrizioni();



-- 2.	TRG_Max_Iscritti
CREATE OR REPLACE FUNCTION public.fn_check_max_iscritti()
RETURNS TRIGGER AS $$
DECLARE
    iscritti_attuali INTEGER;
    limite_massimo INTEGER;
BEGIN
    -- Passaggio 1: Recuperiamo il limite massimo di iscritti consentito per l'hackathon
    -- Leggiamo dalla tabella 'hackathon' la colonna 'max_iscritti'
    -- usando l'id_hackathon della riga che stiamo provando a inserire (NEW.id_hackathon)
    SELECT max_iscritti INTO limite_massimo
    FROM public.hackathon
    WHERE id_hackathon = NEW.id_hackathon;

    -- Passaggio 2: Contiamo quante iscrizioni esistono già per questo specifico hackathon
    -- Eseguiamo un conteggio sulla tabella 'iscrizione'
    SELECT COUNT(*) INTO iscritti_attuali
    FROM public.iscrizione
    WHERE id_hackathon = NEW.id_hackathon;

    -- Passaggio 3: Controllo logico
    -- Se il numero di iscritti attuali è uguale o superiore al limite, generiamo l'errore
    IF (iscritti_attuali >= limite_massimo) THEN
        RAISE EXCEPTION 'Errore: Capacità massima raggiunta. L hackathon (ID: %) accetta al massimo % iscritti.', 
                        NEW.id_hackathon, limite_massimo;
    END IF;

    -- Se il controllo passa (c'è ancora posto), la funzione restituisce NEW e l'inserimento avviene
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_max_iscritti
BEFORE INSERT ON public.iscrizione
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_max_iscritti();



--3.	TRG_Controllo_Capienza_Team
CREATE OR REPLACE FUNCTION public.fn_check_capienza_team()
RETURNS TRIGGER AS $$
DECLARE
    membri_attuali INTEGER;
    limite_team INTEGER;
    id_hackerathon_team INTEGER;
BEGIN
    -- Passaggio 1: Recuperiamo l'ID dell'hackathon a cui appartiene il team
    -- e il limite di dimensione massima (max_dim_team) definito per quell'evento.
    SELECT h.id_hackathon, h.max_dim_team 
    INTO id_hackerathon_team, limite_team
    FROM public.team t
    JOIN public.hackathon h ON t.id_hackathon = h.id_hackathon
    WHERE t.id_team = NEW.id_team;

    -- Passaggio 2: Contiamo quanti partecipanti fanno già parte di quel team.
    -- Cerchiamo nella tabella 'partecipante' quanti hanno quell'id_team.
    SELECT COUNT(*) INTO membri_attuali
    FROM public.partecipante
    WHERE id_team = NEW.id_team;

    -- Passaggio 3: Controllo logico.
    -- Se il numero di membri ha già raggiunto il limite, blocchiamo la richiesta.
    IF (membri_attuali >= limite_team) THEN
        RAISE EXCEPTION 'Operazione negata: Il team (ID: %) ha già raggiunto la dimensione massima di % persone prevista per questo hackathon.', 
                        NEW.id_team, limite_team;
    END IF;

    -- Se c'è spazio, la richiesta può essere inserita o aggiornata
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Creazione del trigger sulla tabella richiesta_adesione
-- Lo attiviamo sia su INSERT (nuova richiesta) che su UPDATE (se si cambia stato)
CREATE TRIGGER trg_controllo_capienza_team
BEFORE INSERT OR UPDATE ON public.richiesta_adesione
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_capienza_team();



-- 4.	TRG_Blocco_Team_Definitivi

-- Trigger 4A: trg_blocco_team_definitivi
CREATE OR REPLACE FUNCTION public.fn_check_team_definitivi()
RETURNS TRIGGER AS $$
DECLARE
    data_inizio_evento DATE;
BEGIN
    -- Passaggio 1: Recuperiamo la data di inizio dell'hackathon.
    -- Dobbiamo capire a quale hackathon fa riferimento il team che si sta creando o modificando.
    SELECT data_inizio INTO data_inizio_evento
    FROM public.hackathon
    WHERE id_hackathon = NEW.id_hackathon;

    -- Passaggio 2: Controllo temporale.
    -- Se oggi (CURRENT_DATE) mancano meno di 2 giorni all'inizio, i team sono congelati.
    IF (CURRENT_DATE > (data_inizio_evento - INTERVAL '2 days')) THEN
        RAISE EXCEPTION 'Errore: I team per questo hackathon sono definitivi. Non è più possibile creare o modificare gruppi a meno di 48 ore dall evento.';
    END IF;

    -- Se siamo ancora nel periodo di registrazione, l'operazione è permessa
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Creazione del trigger sulla tabella Team
-- Blocca la creazione di nuovi team o il cambio di nome/dati di quelli esistenti
CREATE TRIGGER trg_blocco_team_definitivi
BEFORE INSERT OR UPDATE ON public.team
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_team_definitivi();



-- Trigger 4B: trg_blocco_richieste_definitive
CREATE OR REPLACE FUNCTION public.fn_check_richieste_definitive()
RETURNS TRIGGER AS $$
DECLARE
    data_inizio_evento DATE;
BEGIN
    -- Recuperiamo la data passando per la tabella team
    SELECT h.data_inizio INTO data_inizio_evento
    FROM public.team t
    JOIN public.hackathon h ON t.id_hackathon = h.id_hackathon
    WHERE t.id_team = NEW.id_team;

    -- Controllo temporale (scadenza 2 giorni)
    IF (data_inizio_evento IS NOT NULL AND CURRENT_DATE > (data_inizio_evento - INTERVAL '2 days')) THEN
        RAISE EXCEPTION 'Errore: I team per questo hackathon sono definitivi. Non è più possibile inviare o modificare richieste.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 3. Crea il nuovo trigger associato alla nuova funzione corretta
CREATE TRIGGER trg_blocco_richieste_definitive
BEFORE INSERT OR UPDATE ON public.richiesta_adesione
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_richieste_definitive();



--5.	TRG_Coesione_Team_Hackathon
CREATE OR REPLACE FUNCTION public.fn_check_coesione_team_hackathon()
RETURNS TRIGGER AS $$
DECLARE
    hackathon_partecipante INTEGER;
    hackathon_team INTEGER;
BEGIN
    -- Passaggio 1: Troviamo a quale hackathon è iscritto il partecipante
    -- che sta inviando/ricevendo la richiesta.
    SELECT id_hackathon INTO hackathon_partecipante
    FROM public.iscrizione
    WHERE id_partecipante = NEW.id_partecipante;

    -- Passaggio 2: Troviamo a quale hackathon appartiene il team di destinazione.
    SELECT id_hackathon INTO hackathon_team
    FROM public.team
    WHERE id_team = NEW.id_team;

    -- Passaggio 3: Confronto logico.
    -- Se gli ID degli hackathon non coincidono, solleviamo un errore.
    IF (hackathon_partecipante <> hackathon_team) THEN
        RAISE EXCEPTION 'Errore di coerenza: Il partecipante (ID: %) è iscritto a un hackathon diverso da quello del team (ID: %).', 
                        NEW.id_partecipante, NEW.id_team;
    END IF;

    -- Se appartengono allo stesso evento, l'operazione procede.
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Creazione del trigger sulla tabella richiesta_adesione
-- Lo attiviamo su INSERT perché il controllo deve avvenire al momento della creazione della richiesta.
CREATE TRIGGER trg_coesione_team_hackathon
BEFORE INSERT ON public.richiesta_adesione
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_coesione_team_hackathon();



-- 6.	TRG_Giudice_Autorizzato

-- TRIGGER 6A:
CREATE OR REPLACE FUNCTION public.fn_check_giudice_autorizzato_voto()
RETURNS TRIGGER AS $$
DECLARE
    v_stato_invito VARCHAR(9);
    v_id_hackathon_team INTEGER;
BEGIN
    -- Passaggio 1: Identifichiamo l'Hackathon di riferimento.
    -- Poiché il giudice sta votando/commentando un TEAM, dobbiamo capire 
    -- a quale hackathon appartiene quel team specifico.
    SELECT id_hackathon INTO v_id_hackathon_team
    FROM public.team
    WHERE id_team = NEW.id_team;

    -- Passaggio 2: Verifichiamo la presenza di un invito accettato.
    -- Cerchiamo nella tabella 'invito' se esiste una corrispondenza tra
    -- questo Giudice (NEW.id_giudice) e l'Hackathon del team.
    SELECT stato_invito INTO v_stato_invito
    FROM public.invito
    WHERE id_giudice = NEW.id_giudice 
      AND id_hackathon = v_id_hackathon_team;

    -- Passaggio 3: Controllo autorizzazione.
    -- Se la riga non esiste (v_stato_invito è NULL) o lo stato non è 'accettato'
    IF (v_stato_invito IS NULL OR v_stato_invito <> 'accettato') THEN
        RAISE EXCEPTION 'Accesso negato: Il giudice (ID: %) non risulta tra i giudici che hanno accettato l invito per questo Hackathon.', 
                        NEW.id_giudice;
    END IF;

    -- Se l'invito esiste ed è accettato, il trigger permette l'operazione
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Creazione del trigger sulla tabella VALUTAZIONE
-- Impedisce l'inserimento di voti non autorizzati
CREATE TRIGGER trg_giudice_autorizzato_voto
BEFORE INSERT ON public.valutazione
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_giudice_autorizzato_voto();



-- TRIGGER 6B:
CREATE OR REPLACE FUNCTION public.fn_check_giudice_autorizzato_commento()
RETURNS TRIGGER AS $$
DECLARE
    v_stato_invito VARCHAR(9);
    v_id_hackathon_team INTEGER;
BEGIN
    -- Risaliamo all'hackathon passando dal progress_update e dal team
    SELECT t.id_hackathon INTO v_id_hackathon_team
    FROM public.progress_update pu
    JOIN public.team t ON pu.id_team = t.id_team
    WHERE pu.id_update = NEW.id_update;

    -- Verifichiamo l'invito del giudice
    SELECT stato_invito INTO v_stato_invito
    FROM public.invito
    WHERE id_giudice = NEW.id_giudice AND id_hackathon = v_id_hackathon_team;

    IF (v_stato_invito IS NULL OR v_stato_invito <> 'accettato') THEN
        RAISE EXCEPTION 'Accesso negato: Il giudice (ID: %) non può commentare. Non ha accettato l''invito per questo Hackathon.', NEW.id_giudice;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_giudice_autorizzato_commento
BEFORE INSERT ON public.commento
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_giudice_autorizzato_commento();



-- 7.	TRG_Accettazione_Adesione
CREATE OR REPLACE FUNCTION public.fn_accettazione_adesione()
RETURNS TRIGGER AS $$
DECLARE
    v_team_attuale INTEGER;
BEGIN
    -- Il trigger agisce solo se lo stato passa ad 'accettato'
    IF (NEW.stato_richiesta = 'accettata') THEN
        
        -- Verifichiamo se il partecipante ha già un team assegnato nella tabella partecipante
        SELECT id_team INTO v_team_attuale
        FROM public.partecipante
        WHERE id_partecipante = NEW.id_partecipante;

        -- Se ha già un team, blocchiamo l'operazione
        IF (v_team_attuale IS NOT NULL) THEN
            RAISE EXCEPTION 'Errore: Il partecipante (ID: %) appartiene già al team %. Deve lasciarlo prima di poterne accettare uno nuovo.', 
                            NEW.id_partecipante, v_team_attuale;
        END IF;

        -- Se il controllo passa, aggiorniamo il team del partecipante
        UPDATE public.partecipante
        SET id_team = NEW.id_team
        WHERE id_partecipante = NEW.id_partecipante;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_accettazione_adesione
AFTER UPDATE ON public.richiesta_adesione
FOR EACH ROW
WHEN (OLD.stato_richiesta IS DISTINCT FROM NEW.stato_richiesta)
EXECUTE FUNCTION public.fn_accettazione_adesione();



-- 8 TRG_DISGIUNZIONE_PARTECIPANTE
CREATE OR REPLACE FUNCTION public.fn_check_disgiunzione_partecipante()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM public.organizzatore WHERE email = NEW.email) OR
       EXISTS (SELECT 1 FROM public.giudice WHERE email = NEW.email) THEN
        RAISE EXCEPTION 'Errore di Integrità: L''email % è già registrata nel sistema con un altro ruolo (Organizzatore o Giudice).', NEW.email;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_disgiunzione_partecipante
BEFORE INSERT OR UPDATE OF email ON public.partecipante
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_disgiunzione_partecipante();




-- 9 TRG_DISGIUNZIONE_GIUDICE
CREATE OR REPLACE FUNCTION public.fn_check_disgiunzione_giudice()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM public.organizzatore WHERE email = NEW.email) OR
       EXISTS (SELECT 1 FROM public.partecipante WHERE email = NEW.email) THEN
        RAISE EXCEPTION 'Errore di Integrità: L''email % è già registrata nel sistema con un altro ruolo (Organizzatore o Partecipante).', NEW.email;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_disgiunzione_giudice
BEFORE INSERT OR UPDATE OF email ON public.giudice
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_disgiunzione_giudice();




-- 10 TRG_DISGIUNZIONE_ORGANIZZATORE
CREATE OR REPLACE FUNCTION public.fn_check_disgiunzione_organizzatore()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM public.giudice WHERE email = NEW.email) OR
       EXISTS (SELECT 1 FROM public.partecipante WHERE email = NEW.email) THEN
        RAISE EXCEPTION 'Errore di Integrità: L''email % è già registrata nel sistema con un altro ruolo (Giudice o Partecipante).', NEW.email;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_disgiunzione_organizzatore
BEFORE INSERT OR UPDATE OF email ON public.organizzatore
FOR EACH ROW
EXECUTE FUNCTION public.fn_check_disgiunzione_organizzatore();





-- FUNCTION: public.fn_abbandona_team(integer)

-- DROP FUNCTION IF EXISTS public.fn_abbandona_team(integer);

CREATE OR REPLACE FUNCTION public.fn_abbandona_team(
	p_id_partecipante integer)
    RETURNS void
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$
BEGIN
    -- Aggiorniamo la tabella partecipante impostando id_team a NULL
    UPDATE public.partecipante
    SET id_team = NULL
    WHERE id_partecipante = p_id_partecipante;

    -- Notifica di successo nei log di pgAdmin
    RAISE NOTICE 'Il partecipante con ID % ha lasciato il proprio team.', p_id_partecipante;
END;
$BODY$;

ALTER FUNCTION public.fn_abbandona_team(integer)
    OWNER TO postgres;




-- View: public.vista_medie_team

-- DROP VIEW public.vista_medie_team;

CREATE OR REPLACE VIEW public.vista_medie_team
 AS
 SELECT t.id_team,
    t.nome_team AS nome_squadra,
    t.id_hackathon,
    avg(v.voto) AS media_voti
   FROM team t
     JOIN valutazione v ON t.id_team = v.id_team
  GROUP BY t.id_team, t.nome_team, t.id_hackathon;

ALTER TABLE public.vista_medie_team
    OWNER TO postgres;



-- FUNCTION: public.genera_classifica(integer)

-- DROP FUNCTION IF EXISTS public.genera_classifica(integer);

CREATE OR REPLACE FUNCTION public.genera_classifica(
	p_id_hackathon integer)
    RETURNS TABLE(squadra character varying, punteggio numeric) 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$
BEGIN
    RETURN QUERY
    SELECT
        nome_squadra,
        media_voti
    FROM public.vista_medie_team
    WHERE id_hackathon = p_id_hackathon
    ORDER BY media_voti DESC;
END;
$BODY$;

ALTER FUNCTION public.genera_classifica(integer)
    OWNER TO postgres;



