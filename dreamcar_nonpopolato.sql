CREATE USER NoleggioDB IDENTIFIED BY admin_pw; 
GRANT ALL PRIVILEGES TO NoleggioDB;

DROP TABLE Sinistro; 
DROP TABLE Consegna; 
DROP TABLE Ritiro; 
DROP TABLE Manutenzione; 
DROP TABLE Veicolo; 
DROP TABLE Attivita; 
DROP TABLE Comune; 
DROP TABLE Fattura; 
DROP TABLE Provincia; 
DROP TABLE Contratto_Assicurativo; 
DROP TABLE Prenotazione; 
DROP TABLE Modello; 
DROP TABLE Regione; 
DROP TABLE Agenzia_Assicurativa; 
DROP TABLE Tipo_Assicurazione; 
DROP TABLE Categoria; 
DROP TABLE Marca; 
DROP TABLE Cliente;

alter session set NLS_DATE_FORMAT='DD-MON-YY HH24:MI:SS'; 

CREATE TABLE Cliente 
( 
CF_Cliente CHAR(16) PRIMARY KEY, 
Nome_Cliente VARCHAR(25) NOT NULL, 
Cognome_Cliente VARCHAR(25) NOT NULL, 
DataNascita_Cliente DATE NOT NULL, 
NumeroTelefono_Cliente VARCHAR(11) UNIQUE NOT NULL, 
CONSTRAINT vincolo_cf_cliente CHECK (REGEXP_LIKE(CF_Cliente, '^[A-Z]{6}\d{2}[AZ]\d{2}[A-Z]\d{3}[A-Z]$')), 
CONSTRAINT vincolo_n_cliente CHECK (REGEXP_LIKE(Nome_Cliente, '^[A-Za-z ]{2,25}$')), 
CONSTRAINT vincolo_c_cliente CHECK (REGEXP_LIKE(Cognome_Cliente, '^[A-Za-z ]{2,25}$')), 
CONSTRAINT vincolo_num CHECK (LENGTH(NumeroTelefono_Cliente) BETWEEN 9 AND 11 AND 
REGEXP_LIKE(NumeroTelefono_Cliente, '^[0-9]+$')) 
);

CREATE TABLE Marca 
( 
NomeMarca VARCHAR(25) PRIMARY KEY, 
Nazionalita VARCHAR(25) NOT NULL, 
CONSTRAINT vincolo_n_marca CHECK (REGEXP_LIKE(NomeMarca, 
'^[[:print:]]{2,25}+$')), 
CONSTRAINT vincolo_nazionalita CHECK (REGEXP_LIKE(Nazionalita, 
'^[[:print:]]{2,25}$')) 
);  

CREATE TABLE Categoria 
( 
NomeCategoria VARCHAR(25) PRIMARY KEY, 
PrezzoGiornaliero NUMBER(6,2) NOT NULL, 
CONSTRAINT vincolo_categoria CHECK (REGEXP_LIKE(NomeCategoria, '^[A-Za-z 
]{2,25}$')), 
CONSTRAINT vincolo_prezzogiornaliero CHECK (PrezzoGiornaliero > 0) 
); 

CREATE TABLE Tipo_Assicurazione 
( 
CodiceTipologia VARCHAR(5) PRIMARY KEY, 
NomeTipologia VARCHAR(40) UNIQUE NOT NULL, 
CONSTRAINT vincolo_nome_tipologia CHECK (REGEXP_LIKE(NomeTipologia, '^[A-Za-z 
()]{2,40}$')), 
CONSTRAINT vincolo_tipologia CHECK (REGEXP_LIKE(CodiceTipologia, '^[A-Z]{2,5}$')) 
);

CREATE TABLE Agenzia_Assicurativa 
( 
CodiceANIA CHAR(4) PRIMARY KEY, 
NomeAgenzia VARCHAR(70) NOT NULL, 
TelefonoAgenzia VARCHAR(11) UNIQUE NOT NULL, 
CONSTRAINT vincolo_codice_agenzia CHECK (LENGTH(CodiceANIA) = 4), 
CONSTRAINT vincolo_nome_agenzia CHECK (REGEXP_LIKE(NomeAgenzia, 
'^[[:print:]]{2,70}+$')), 
CONSTRAINT vincolo_num_agenzia CHECK (LENGTH(TelefonoAgenzia) BETWEEN 9 AND 11 
AND REGEXP_LIKE(TelefonoAgenzia, '^[0-9]+$')) 
); 

CREATE TABLE Regione 
( 
CodiceIstat_Regione NUMBER(2) PRIMARY KEY, 
NomeRegione VARCHAR(25) UNIQUE NOT NULL, 
CONSTRAINT vincolo_codice_regione CHECK (CodiceIstat_Regione BETWEEN 1 AND 20), 
CONSTRAINT vincolo_nome_regione CHECK (REGEXP_LIKE(NomeRegione, '^[A-Za-z 
]{2,25}$')) 
);

CREATE TABLE Modello 
( 
  NomeModello VARCHAR(25) NOT NULL, 
  AnnoModello NUMBER(4) NOT NULL, 
  Posti NUMBER(1), 
  NomeMarca VARCHAR(25) NOT NULL, 
  NomeCategoria VARCHAR(25) NOT NULL, 
  PRIMARY KEY (NomeModello, AnnoModello), 
  FOREIGN KEY (NomeMarca) REFERENCES Marca(NomeMarca), 
  FOREIGN KEY (NomeCategoria) REFERENCES Categoria(NomeCategoria), 
  CONSTRAINT vincolo_nome_modello CHECK (REGEXP_LIKE(NomeModello, 
'^[[:print:]]{2,25}+$')), 
  CONSTRAINT vincolo_nome_marca CHECK (REGEXP_LIKE(NomeMarca, 
'^[[:print:]]{2,25}+$')), 
  CONSTRAINT vincolo_num_posti CHECK (Posti >= 2 AND Posti <= 9), 
  CONSTRAINT vincolo_nome_categoria CHECK (REGEXP_LIKE(NomeCategoria, '^[A-Za-z 
]{2,25}$')) 
);

CREATE TABLE Prenotazione 
( 
  DataPrenotazione DATE DEFAULT SYSDATE PRIMARY KEY, 
  Inizio_Noleggio DATE NOT NULL, 
  Fine_Noleggio DATE NOT NULL, 
  CF_Cliente CHAR(16) NOT NULL, 
  NomeModello VARCHAR(25) NOT NULL, 
  AnnoModello NUMBER(4) NOT NULL, 
  FOREIGN KEY (CF_Cliente) REFERENCES Cliente(CF_Cliente), 
  FOREIGN KEY (NomeModello, AnnoModello) REFERENCES Modello(NomeModello, 
AnnoModello), 
  CONSTRAINT vincolo_inizio CHECK (Inizio_Noleggio >= DataPrenotazione), 
  CONSTRAINT vincolo_fine CHECK (Fine_Noleggio > Inizio_Noleggio), 
  CONSTRAINT vincolo_cf_cliente_pren CHECK (REGEXP_LIKE(CF_Cliente, '^[A
Z]{6}\d{2}[A-Z]\d{2}[A-Z]\d{3}[A-Z]$')), 
  CONSTRAINT vincolo_nome_modello_pren CHECK (REGEXP_LIKE(NomeModello, 
'^[[:print:]]{2,50}+$')) 
);

CREATE TABLE Contratto_Assicurativo 
( 
N_Polizza CHAR(8) PRIMARY KEY, 
Franchigia NUMBER(3) DEFAULT 0, 
DataAssicurazione DATE DEFAULT SYSDATE, 
CodiceTipologia VARCHAR(5) NOT NULL, 
CodiceANIA CHAR(4) NOT NULL, 
FOREIGN KEY (CodiceTipologia) REFERENCES Tipo_Assicurazione(CodiceTipologia), 
FOREIGN KEY (CodiceANIA) REFERENCES Agenzia_Assicurativa(CodiceANIA), 
CONSTRAINT vincolo_franchigia CHECK (Franchigia >= 0 AND Franchigia <= 100), 
CONSTRAINT vincolo_nPolizza CHECK (LENGTH(N_Polizza) = 8 AND 
REGEXP_LIKE(N_Polizza, '^[0-9]+$')), 
CONSTRAINT vincolo_tipologia_contr CHECK (REGEXP_LIKE(CodiceTipologia, '^[A
Z]{2,5}$')), 
CONSTRAINT vincolo_codice_agenzia_contr CHECK (LENGTH(CodiceANIA) = 4) 
); 

CREATE TABLE Provincia 
( 
SiglaProvincia CHAR(2) PRIMARY KEY, 
NomeProvincia VARCHAR(25) NOT NULL, 
CodiceIstat_Regione NUMBER(2) NOT NULL, 
FOREIGN KEY (CodiceIstat_Regione) REFERENCES Regione(CodiceIstat_Regione), 
CONSTRAINT vincolo_sigla  CHECK (LENGTH(SiglaProvincia) = 2 AND 
REGEXP_LIKE(SiglaProvincia, '^[A-Z]{2}$')), 
CONSTRAINT vincolo_nome_provincia CHECK (REGEXP_LIKE(NomeProvincia, '^[A-Za-z 
]{2,25}$')), 
CONSTRAINT vincolo_regione_prov CHECK (CodiceIstat_Regione BETWEEN 0 AND 20) 
); 

CREATE TABLE Fattura 
( 
NumeroFattura CHAR(10) PRIMARY KEY, 
DataFattura DATE DEFAULT SYSDATE NOT NULL, 
ImportoFattura NUMBER(7,2) NOT NULL, 
DataPrenotazione DATE NOT NULL, 
FOREIGN KEY (DataPrenotazione) REFERENCES Prenotazione(DataPrenotazione), 
CONSTRAINT vincolo_data_fattura CHECK (DataFattura >= DataPrenotazione), 
CONSTRAINT vincolo_numero_fattura CHECK (LENGTH(NumeroFattura) = 10 AND 
REGEXP_LIKE(NumeroFattura, '^[0-9]+$')), 
CONSTRAINT vincolo_importo CHECK (ImportoFattura > 0) 
);

CREATE TABLE Comune 
( 
CodiceIstat_Comune CHAR(4) PRIMARY KEY, 
NomeComune VARCHAR(50) NOT NULL, 
SiglaProvincia CHAR(2) NOT NULL, 
FOREIGN KEY (SiglaProvincia) REFERENCES Provincia(SiglaProvincia), 
CONSTRAINT vincolo_codice_comune CHECK (REGEXP_LIKE(CodiceIstat_Comune, '^[A
Z]{1}[0-9]{3}$')), 
CONSTRAINT vincolo_nome_comune CHECK (REGEXP_LIKE(NomeComune, 
'^[[:print:]]{2,50}+$')), -- ammette tutto quello che Ã¨ stampabile 
CONSTRAINT vincolo_sigla_provincia_com  CHECK (LENGTH(SiglaProvincia) = 2 AND 
REGEXP_LIKE(SiglaProvincia, '^[A-Z]{2}$')) 
);

CREATE TABLE Attivita 
( 
  PIVA_Attivita CHAR(11) PRIMARY KEY, 
  NumeroTelefonoA VARCHAR(11) UNIQUE, 
  NomeTitolareA VARCHAR(25), 
  CognomeTitolareA VARCHAR(25), 
  Via VARCHAR(50), 
  Discriminante CHAR(1) NOT NULL, 
  CodiceIstat_Comune CHAR(4) NOT NULL, 
  FOREIGN KEY (CodiceIstat_Comune) REFERENCES Comune(CodiceIstat_Comune), 
  CONSTRAINT vincolo_piva_attivita CHECK (LENGTH(PIVA_Attivita) = 11), 
  CONSTRAINT vincolo_n_titolare CHECK (REGEXP_LIKE(NomeTitolareA, '^[A-Za-z 
]{2,25}$')), 
  CONSTRAINT vincolo_c_titolare CHECK (REGEXP_LIKE(CognomeTitolareA, '^[A-Za-z 
]{2,25}$')), 
  CONSTRAINT vincolo_num_attivita CHECK (LENGTH(NumeroTelefonoA) BETWEEN 9 AND 11), 
  CONSTRAINT vincolo_discriminante CHECK (Discriminante IN ('s', 'S','o', 'O')), 
  -- s -> sede e o->officina 
  CONSTRAINT vincolo_via_attivita CHECK (LENGTH(Via) BETWEEN 2 AND 50 AND 
REGEXP_LIKE(Via, '^[[:print:]]{2,50}+$')), -- ammette tutto quello che Ã¨ stampabile 
  CONSTRAINT vincolo_codice_comune_att CHECK (REGEXP_LIKE(CodiceIstat_Comune, '^[A
Z]{1}[0-9]{3}$')) 
);

CREATE TABLE Veicolo 
( 
  Targa CHAR(7) PRIMARY KEY, 
  Colore VARCHAR(25), 
  N_Telaio CHAR(17), 
  Anno_Immatricolazione NUMBER(4), 
  PrezzoAcquisto NUMBER(8,2) NOT NULL, 
  Trasmissione VARCHAR(25) NOT NULL, -- manuale o automatica 
  Trazione VARCHAR(25) NOT NULL, 
  Cavalli NUMBER(4), 
  Alimentazione VARCHAR(25), 
  Porte NUMBER(1), 
  NomeModello VARCHAR(25) NOT NULL, 
  AnnoModello NUMBER(4) NOT NULL, 
  N_Polizza CHAR(8) NOT NULL, 
  PIVA_Sede_Start CHAR(11) NOT NULL, 
  FOREIGN KEY (NomeModello, AnnoModello) REFERENCES Modello(NomeModello, 
AnnoModello), 
  FOREIGN KEY (N_Polizza) REFERENCES Contratto_Assicurativo(N_Polizza),
   FOREIGN KEY (PIVA_Sede_Start) REFERENCES Attivita(PIVA_Attivita), 
  CONSTRAINT vincolo_targa CHECK (REGEXP_LIKE(Targa, '^[A-Z]{2}[0-9]{3}[A
Z]{2}$')), 
  CONSTRAINT vincolo_colore CHECK (REGEXP_LIKE(Colore, '^[A-Za-z ]{2,25}$')), 
  CONSTRAINT vincolo_Ntelaio CHECK (LENGTH(N_Telaio) = 17 AND REGEXP_LIKE(N_Telaio, 
'^[A-Z0-9]{17}$')), 
  CONSTRAINT vincolo_prezzo_acquisto CHECK (PrezzoAcquisto >= 0), 
  CONSTRAINT vincolo_trasmissione CHECK (Trasmissione IN ('manuale', 
'automatica','Manuale', 'Automatica','MANUALE', 'AUTOMATICA')), 
  CONSTRAINT vincolo_trazione CHECK (Trazione IN ('anteriore', 
'Anteriore','ANTERIORE','posteriore','Posteriore', 'POSTERIORE', 
'integrale','Integrale', 'INTEGRALE')), 
  CONSTRAINT vincolo_cavalli CHECK (Cavalli > 0), 
  CONSTRAINT vincolo_alimentazione CHECK (Alimentazione IN 
('Diesel','diesel','DIESEL','Benzina','benzina','BENZINA','Gpl','gpl','GPL','metano
 ','Metano','METANO','elettrica','Elettrica','ELETTRICA','ibrido-benzina','Ibrido
Benzina','IBRIDO-BENZINA','ibrido-diesel','Ibrido-Diesel','IBRIDO-DIESEL')), 
  CONSTRAINT vincolo_porte CHECK (Porte >= 2 AND Porte <= 5), 
  CONSTRAINT vincolo_nome_modello_veic CHECK (REGEXP_LIKE(NomeModello, 
'^[[:print:]]{2,25}+$')), 
  CONSTRAINT vincolo_nPolizza_veic  CHECK (LENGTH(N_Polizza) = 8 AND 
REGEXP_LIKE(N_Polizza, '^[0-9]+$')), 
  CONSTRAINT vincolo_sede_start CHECK (LENGTH(PIVA_Sede_Start) = 11) 
);

CREATE TABLE Manutenzione 
( 
  DataInizioMan DATE DEFAULT SYSDATE PRIMARY KEY, --  DEFAULT SYSDATE 
  DataFineMan DATE DEFAULT NULL, 
  Costo FLOAT NOT NULL, 
  Targa CHAR(7) NOT NULL, 
  PIVA_Officina CHAR(11) NOT NULL, 
  FOREIGN KEY (Targa) REFERENCES Veicolo(Targa), 
  FOREIGN KEY (PIVA_Officina) REFERENCES Attivita(PIVA_Attivita), 
  CONSTRAINT vincolo_fine_manutenzione CHECK (DataFineMan >= DataInizioMan), 
  CONSTRAINT vincolo_costo CHECK (Costo >= 0), 
  CONSTRAINT vincolo_targa_man CHECK (REGEXP_LIKE(Targa, '^[A-Z]{2}[0-9]{3}[A
Z]{2}$')), 
  CONSTRAINT vincolo_piva_officina CHECK (LENGTH(PIVA_Officina) = 11) 
); 

CREATE TABLE Ritiro 
( 
  Data_Ritiro DATE DEFAULT SYSDATE PRIMARY KEY, 
  Targa CHAR(7) NOT NULL, 
  PIVA_Sede CHAR(11) NOT NULL, 
  DataPrenotazione DATE NOT NULL, 
  FOREIGN KEY (Targa) REFERENCES Veicolo(Targa), 
  FOREIGN KEY (PIVA_Sede) REFERENCES Attivita(PIVA_Attivita), 
  FOREIGN KEY (DataPrenotazione) REFERENCES Prenotazione(DataPrenotazione), 
  CONSTRAINT vincolo_ritiro CHECK (Data_Ritiro >= DataPrenotazione), 
  CONSTRAINT vincolo_targa_rit CHECK (REGEXP_LIKE(Targa, '^[A-Z]{2}[0-9]{3}[A
Z]{2}$')), 
  CONSTRAINT vincolo_piva_sede_rit CHECK (LENGTH(PIVA_Sede) = 11) 
);

CREATE TABLE Consegna 
( 
  Data_Consegna DATE DEFAULT SYSDATE PRIMARY KEY, 
  PIVA_Sede CHAR(11) NOT NULL, 
  Data_Ritiro DATE NOT NULL, 
  FOREIGN KEY (PIVA_Sede) REFERENCES Attivita(PIVA_Attivita), 
  FOREIGN KEY (Data_Ritiro) REFERENCES Ritiro(Data_Ritiro), 
  CONSTRAINT vincolo_consegna CHECK (Data_Consegna > Data_Ritiro), 
  CONSTRAINT vincolo_piva_sede_con CHECK (LENGTH(PIVA_Sede) = 11) 
);

CREATE TABLE Sinistro 
( 
  DataSinistro DATE DEFAULT SYSDATE PRIMARY KEY, 
  StimaDanni NUMBER(7,2) DEFAULT 0, 
  DanniEffettivi NUMBER(7,2) DEFAULT 0, 
  Data_Consegna DATE NOT NULL, 
  FOREIGN KEY (Data_Consegna) REFERENCES Consegna(Data_Consegna), 
  CONSTRAINT vincolo_stima_danni CHECK (StimaDanni >= 0), 
  CONSTRAINT vincolo_consegna_sin CHECK (DataSinistro >= Data_Consegna), 
  CONSTRAINT vincolo_danni_effettivi CHECK (DanniEffettivi >= 0) 
); 

CREATE OR REPLACE TRIGGER trigger_check_maggiorenni 
BEFORE INSERT OR UPDATE ON Cliente 
FOR EACH ROW 
DECLARE 
  giorni INT; 
BEGIN 
  giorni := TRUNC(SYSDATE) - TRUNC(:NEW.DataNascita_Cliente); 
 
  IF giorni < (365 * 18) THEN 
    RAISE_APPLICATION_ERROR(-1, 'Il cliente deve essere maggiorenne.'); 
  END IF; 
END; 

CREATE OR REPLACE TRIGGER trigger_anno_modello 
BEFORE INSERT OR UPDATE ON Modello 
FOR EACH ROW 
DECLARE 
    anno_inserito NUMBER; 
    anno_corrente NUMBER; 
BEGIN 
    anno_inserito := EXTRACT(YEAR FROM :NEW.AnnoModello); 
    anno_corrente := EXTRACT(YEAR FROM SYSDATE); 
 
    IF anno_inserito > anno_corrente THEN 
        RAISE_APPLICATION_ERROR(-20001, 'L''anno inserito per il modello deve 
essere minore o uguale all''anno corrente.'); 
    END IF; 
END;

CREATE OR REPLACE TRIGGER trigger_targa_categoria 
BEFORE INSERT OR UPDATE ON Ritiro 
FOR EACH ROW 
DECLARE 
  categoria_prenotazione VARCHAR(25); 
  categoria_auto VARCHAR(25); 
BEGIN 
 
  SELECT M.NomeCategoria 
  INTO categoria_prenotazione 
  FROM Prenotazione P 
  JOIN Modello M ON P.NomeModello = M.NomeModello AND P.AnnoModello = 
M.AnnoModello 
  WHERE P.DataPrenotazione = :NEW.DataPrenotazione; 
  SELECT M.NomeCategoria 
  INTO categoria_auto 
  FROM Veicolo V 
  JOIN Modello M ON V.NomeModello = M.NomeModello AND V.AnnoModello = 
M.AnnoModello 
  WHERE V.Targa = :NEW.Targa; 
  IF categoria_auto <> categoria_prenotazione THEN 
    RAISE_APPLICATION_ERROR(-2, 'La targa inserita non appartiene alla stessa 
categoria dell''auto prenotata.'); 
  END IF; 
END;

CREATE OR REPLACE TRIGGER trigger_data_ritiro 
BEFORE INSERT OR UPDATE ON Ritiro 
FOR EACH ROW 
DECLARE 
    data_inizio_noleggio Prenotazione.Inizio_Noleggio%TYPE; 
    data_fine_noleggio Prenotazione.Fine_Noleggio%TYPE; 
BEGIN 
 
    SELECT Inizio_Noleggio, Fine_Noleggio INTO data_inizio_noleggio, 
data_fine_noleggio 
    FROM Prenotazione 
    WHERE DataPrenotazione = :new.DataPrenotazione; 
 
    IF :new.Data_Ritiro < data_inizio_noleggio OR :new.Data_Ritiro > 
data_fine_noleggio THEN 
        RAISE_APPLICATION_ERROR(-3, 'La data di ritiro deve essere compresa tra 
l''inizio e la fine del periodo di noleggio.'); 
    END IF; 
END; 

CREATE OR REPLACE TRIGGER trigger_sede_ritiro 
BEFORE INSERT OR UPDATE ON Ritiro 
FOR EACH ROW 
DECLARE 
    sede_consegna_attuale Consegna.PIVA_Sede%TYPE; 
BEGIN 
 
    SELECT PIVA_Sede INTO sede_consegna_attuale 
    FROM Consegna 
    WHERE Data_Ritiro = ( 
        SELECT MAX(Data_Ritiro) 
        FROM Ritiro 
        WHERE Targa = :new.Targa 
    ); 
 
    IF :new.PIVA_Sede <> sede_consegna_attuale THEN 
        RAISE_APPLICATION_ERROR(-4, 'Il ritiro del veicolo deve avvenire nella 
stessa sede dell''ultima consegna.'); 
    END IF; 
END; 

CREATE OR REPLACE TRIGGER trigger_ultima_consegna 
BEFORE INSERT OR UPDATE ON Ritiro 
FOR EACH ROW 
DECLARE 
    data_ultimo_ritiro Ritiro.Data_Ritiro%TYPE; 
    data_ultima_consegna Consegna.Data_Consegna%TYPE; 
BEGIN 
    BEGIN 
        SELECT MAX(Data_Ritiro) 
        INTO data_ultimo_ritiro 
        FROM Ritiro 
        WHERE Targa = :new.Targa; 
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN 
            -- Il veicolo non Ã¨ mai stato ritirato (nuovo) 
            NULL; 
    END; 
 
    IF data_ultimo_ritiro IS NOT NULL THEN 
        SELECT MAX(Data_Consegna) 
        INTO data_ultima_consegna 
        FROM Consegna 
        WHERE Data_Ritiro = data_ultimo_ritiro; 
 
        IF data_ultimo_ritiro > data_ultima_consegna THEN
 RAISE_APPLICATION_ERROR(-5, 'Il veicolo deve essere stato 
precedentemente consegnato dall''ultimo cliente per poter essere ritirato.'); 
        END IF; 
    END IF; 
END;

CREATE OR REPLACE TRIGGER trigger_polizza_assicurativa 
BEFORE INSERT OR UPDATE ON Ritiro 
FOR EACH ROW 
DECLARE 
    data_inizio_prenotazione Prenotazione.Inizio_Noleggio%TYPE; 
    data_fine_prenotazione Prenotazione.Fine_Noleggio%TYPE; 
    data_inizio_assicurazione Contratto_Assicurativo.DataAssicurazione%TYPE; 
    data_fine_assicurazione Contratto_Assicurativo.DataAssicurazione%TYPE; 
BEGIN 
    SELECT DataAssicurazione 
    INTO data_inizio_assicurazione 
    FROM Contratto_Assicurativo 
    WHERE N_Polizza = (SELECT N_Polizza FROM Veicolo WHERE Targa = :new.Targa); 
 
    SELECT Inizio_Noleggio, Fine_Noleggio 
    INTO data_inizio_prenotazione, data_fine_prenotazione 
    FROM Prenotazione WHERE DataPrenotazione = :new.DataPrenotazione; 
 
    data_fine_assicurazione := ADD_MONTHS(data_inizio_assicurazione, 12); 
 
    IF data_inizio_prenotazione < data_inizio_assicurazione THEN 
        RAISE_APPLICATION_ERROR(-6, 'Il veicolo non Ã¨ coperto da polizza 
assicurativa nel periodo selezionato.'); 
    ELSIF data_fine_prenotazione > data_fine_assicurazione THEN 
        RAISE_APPLICATION_ERROR(-6, 'Il veicolo non Ã¨ coperto da polizza 
assicurativa nel periodo selezionato.'); 
    END IF; 
END;

CREATE OR REPLACE TRIGGER trigger_ultima_consegna_manutenzione 
BEFORE INSERT OR UPDATE ON Manutenzione 
FOR EACH ROW 
DECLARE 
    data_ultimo_ritiro Ritiro.Data_Ritiro%TYPE; 
    data_ultima_consegna Consegna.Data_Consegna%TYPE; 
BEGIN 
    SELECT MAX(Data_Ritiro) 
    INTO data_ultimo_ritiro 
    FROM Ritiro 
    WHERE Targa = :new.Targa; 
 
    SELECT MAX(Data_Consegna) 
    INTO data_ultima_consegna 
    FROM Consegna 
    WHERE Data_Ritiro = data_ultimo_ritiro; 
 
    IF data_ultima_consegna IS NULL OR data_ultimo_ritiro > 
data_ultima_consegna THEN 
        RAISE_APPLICATION_ERROR(-7, 'Il veicolo deve essere stato 
precedentemente consegnato dall''ultimo cliente per poter andare in 
manutenzione.'); 
    END IF; 
END;

CREATE OR REPLACE TRIGGER trigger_officina_provincia 
BEFORE INSERT OR UPDATE ON Manutenzione 
FOR EACH ROW 
DECLARE 
    provincia_consegna Comune.SiglaProvincia%TYPE; 
    provincia_officina Comune.SiglaProvincia%TYPE; 
BEGIN 
 
    SELECT co.SiglaProvincia 
    INTO provincia_consegna 
    FROM Consegna c 
    JOIN Attivita a ON c.PIVA_Sede = a.PIVA_Attivita 
    JOIN Comune co ON a.CodiceIstat_Comune = co.CodiceIstat_Comune 
    WHERE c.Data_Ritiro = ( 
        SELECT MAX(Data_Ritiro) 
        FROM Ritiro
         WHERE Targa = :new.Targa 
    ); 
 
    SELECT CO.SiglaProvincia 
    INTO provincia_officina 
    FROM Attivita A 
    JOIN Comune CO ON A.CodiceIstat_Comune = CO.CodiceIstat_Comune 
    WHERE A.PIVA_Attivita = :new.PIVA_Officina; 
 
    IF provincia_consegna <> provincia_officina THEN 
        RAISE_APPLICATION_ERROR(-8, 'Il veicolo deve essere inviato in 
un''officina nella stessa provincia dell''ultima consegna.'); 
    END IF; 
END; 

CREATE OR REPLACE TRIGGER trigger_numero_prenotazioni 
BEFORE INSERT OR UPDATE ON Prenotazione 
FOR EACH ROW 
DECLARE 
    numero_prenotazioni INTEGER; 
BEGIN 
 
    SELECT COUNT(*) 
    INTO numero_prenotazioni 
    FROM Prenotazione 
    WHERE CF_Cliente = :new.CF_Cliente 
      AND TRUNC(DataPrenotazione) = TRUNC(:new.DataPrenotazione); 
  
    IF numero_prenotazioni >= 5 THEN 
        RAISE_APPLICATION_ERROR(-9, 'Limite massimo di prenotazioni giornaliere 
superato.'); 
    END IF; 
END;

SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE verifica_disponibilita( 
    in_nome_modello IN VARCHAR2, 
    in_anno_modello IN NUMBER, 
    in_inizio_noleggio IN DATE, 
    in_fine_noleggio IN DATE, 
    out_disponibile OUT NUMBER 
) 
IS 
    v_contatore_prenotazioni NUMBER := 0; 
    v_contatore_manutenzioni NUMBER := 0; 
BEGIN 
    SELECT COUNT(*) INTO v_contatore_prenotazioni 
    FROM Prenotazione p 
    JOIN Modello m ON p.NomeModello = m.NomeModello AND p.AnnoModello = 
m.AnnoModello 
    WHERE m.NomeModello = in_nome_modello 
      AND m.AnnoModello = in_anno_modello 
      AND ((in_inizio_noleggio <= p.Fine_Noleggio AND in_fine_noleggio >= 
p.Inizio_Noleggio) 
           OR (in_inizio_noleggio >= p.Inizio_Noleggio AND in_fine_noleggio <= 
p.Fine_Noleggio)); 
 
    SELECT COUNT(*) INTO v_contatore_manutenzioni 
    FROM Manutenzione m 
    JOIN Veicolo v ON m.Targa = v.Targa 
    JOIN Modello mo ON v.NomeModello = mo.NomeModello AND v.AnnoModello = 
mo.AnnoModello 
    WHERE mo.NomeModello = in_nome_modello 
      AND mo.AnnoModello = in_anno_modello 
      AND ((in_inizio_noleggio <= m.DataFineMan AND in_fine_noleggio >= 
m.DataInizioMan) 
           OR (in_inizio_noleggio >= m.DataInizioMan AND in_fine_noleggio <= 
m.DataFineMan));
 IF v_contatore_prenotazioni > 0 OR v_contatore_manutenzioni > 0 THEN 
        out_disponibile := 0; -- Non disponibile 
    ELSE 
        out_disponibile := 1; -- Disponibile 
    END IF; 
END; 

CREATE OR REPLACE PROCEDURE inserisci_prenotazione( 
  in_Modello IN VARCHAR2, 
  in_Anno IN NUMBER, 
  in_DataInizio IN DATE, 
  in_DataFine IN DATE, 
  in_CFCliente IN CHAR 
) AS 
  disponibile NUMBER; 
BEGIN 
  -- Verifica la disponibilitÃ  del modello 
  verifica_disponibilita(in_Modello, in_Anno, in_DataInizio, in_DataFine, 
disponibile); 
 
  -- Se il modello Ã¨ disponibile (disponibile = 1), procedi con l'inserimento della prenotazione 
  IF disponibile = 1 THEN 
    INSERT INTO Prenotazione(DataPrenotazione, Inizio_Noleggio, Fine_Noleggio, 
CF_Cliente, NomeModello, AnnoModello) 
    VALUES(SYSDATE, in_DataInizio, in_DataFine, in_CFCliente, in_Modello, in_Anno); 
 
    DBMS_OUTPUT.PUT_LINE('Prenotazione inserita con successo.'); 
  ELSE 
    DBMS_OUTPUT.PUT_LINE('Il modello selezionato non Ã¨ disponibile per il periodo 
richiesto.'); 
  END IF; 
END; 
CREATE OR REPLACE PROCEDURE verifica_assicurazioni AS 
BEGIN 
  DECLARE 
    vCount NUMBER; 
  BEGIN 
    SELECT COUNT(*) INTO vCount 
    FROM Veicolo V 
    JOIN Contratto_Assicurativo C ON V.N_Polizza = C.N_Polizza 
    WHERE C.DataAssicurazione + INTERVAL '1' YEAR BETWEEN SYSDATE AND SYSDATE + 
14; 
 
    IF vCount > 0 THEN 
      FOR rec IN ( 
        SELECT V.Targa, V.NomeModello, V.AnnoModello, C.DataAssicurazione + 
INTERVAL '1' YEAR AS DataScadenza, c.n_polizza, t.codicetipologia, 
a.nomeagenzia, a.telefonoagenzia 
        FROM veicolo v 
        JOIN contratto_assicurativo c ON v.n_polizza = c.n_polizza 
        JOIN tipo_assicurazione t ON c.codicetipologia = t.codicetipologia 
        JOIN agenzia_assicurativa a ON c.codiceania = a.codiceania 
        WHERE C.DataAssicurazione + INTERVAL '1' YEAR BETWEEN SYSDATE AND 
SYSDATE + 14 
      ) LOOP 
        DBMS_OUTPUT.PUT_LINE('Targa: ' || rec.Targa || ', Modello: ' || 
rec.NomeModello || ' ' || rec.AnnoModello || ', Data Scadenza: ' || 
TO_CHAR(rec.DataScadenza, 'YYYY-MM-DD') || ', #Polizza: ' || rec.n_polizza || 
', Tipo: ' || rec.codicetipologia || ', Agenzia: ' || rec.nomeagenzia || ', 
Recapito: ' || rec.telefonoagenzia ); 
      END LOOP; 
    ELSE 
      DBMS_OUTPUT.PUT_LINE('Nessun veicolo trovato con contratto di 
assicurazione in scadenza entro 14 giorni.'); 
    END IF; 
  END; 
END; 

CREATE OR REPLACE PROCEDURE media_noleggio_categoria AS 
BEGIN 
  FOR rec IN ( 
    SELECT c.NomeCategoria, TO_CHAR(AVG(p.Fine_Noleggio - p.Inizio_Noleggio), 
'000.00') || ' giorni' AS MediaNoleggio 
    FROM Categoria c 
    JOIN Modello m ON c.NomeCategoria = m.NomeCategoria 
    JOIN Prenotazione p ON m.NomeModello = p.NomeModello AND m.AnnoModello = 
p.AnnoModello 
    GROUP BY c.NomeCategoria 
  ) LOOP 
    DBMS_OUTPUT.PUT_LINE('Categoria: ' || LPAD(rec.NomeCategoria, 15) || ', Media 
Noleggio: ' || LPAD(rec.MediaNoleggio, 20)); 
  END LOOP; 
END;

CREATE OR REPLACE PROCEDURE marca_piu_noleggiata AS 
  vMarca VARCHAR2(25); 
BEGIN 
  SELECT m.NomeMarca INTO vMarca 
  FROM Marca m 
  JOIN Modello mo ON m.NomeMarca = mo.NomeMarca 
  JOIN Prenotazione p ON mo.NomeModello = p.NomeModello AND mo.AnnoModello = 
p.AnnoModello 
  GROUP BY m.NomeMarca 
  ORDER BY COUNT(*) DESC 
  FETCH FIRST 1 ROWS ONLY; 
 
  DBMS_OUTPUT.PUT_LINE('La marca di auto piÃ¹ noleggiata Ã¨: ' || vMarca); 
EXCEPTION 
  WHEN NO_DATA_FOUND THEN 
    DBMS_OUTPUT.PUT_LINE('Nessuna marca di auto presente nel database'); 
END;

CREATE OR REPLACE PROCEDURE registra_manutenzione( 
p_Targa IN Veicolo.Targa%TYPE, 
p_DataInizioMan IN Manutenzione.DataInizioMan%TYPE, 
p_DataFineMan IN Manutenzione.DataFineMan%TYPE, 
p_Costo IN Manutenzione.Costo%TYPE, 
p_PIVA_Sede Manutenzione.PIVA_Officina%TYPE 
) AS 
v_NumeroConsegne NUMBER; 
v_ProvinciaSede Provincia.SiglaProvincia%TYPE; 
v_OfficinaAttuale Attivita.PIVA_Attivita%TYPE; 
v_ProvinciaOfficina Provincia.SiglaProvincia%TYPE; 
BEGIN -- Verifica se il veicolo ha consegne precedenti 
SELECT COUNT(*) INTO v_NumeroConsegne 
FROM Consegna c JOIN Ritiro r 
ON r.targa = p_Targa; 
IF v_NumeroConsegne = 0 THEN 
RAISE_APPLICATION_ERROR(-20001, 'Il veicolo non Ã¨ stato consegnato in nessuna 
sede.'); 
END IF; -- Ricavo la provincia della sede attuale di consegna 
SELECT SiglaProvincia INTO v_ProvinciaSede 
FROM Comune 
WHERE CodiceIstat_Comune = ( 
SELECT CodiceIstat_Comune 
FROM Attivita 
WHERE PIVA_Attivita = p_PIVA_Sede 
); -- Ricavo una officina convenzionata casuale nella stessa provincia della sede attuale di consegna 
SELECT PIVA_Attivita INTO v_OfficinaAttuale 
FROM ( 
SELECT PIVA_Attivita 
FROM Attivita 
WHERE (Discriminante = 'o' OR Discriminante = 'O') 
AND CodiceIstat_Comune IN ( 
SELECT CodiceIstat_Comune 
FROM Comune 
WHERE SiglaProvincia = v_ProvinciaSede 
) 
ORDER BY DBMS_RANDOM.VALUE 
) 
WHERE ROWNUM = 1; 

IF v_OfficinaAttuale IS NULL THEN 
RAISE_APPLICATION_ERROR(-20001, 'Non ci sono sedi nella stessa provincia in cui 
si trova il veicolo.'); 
END IF; -- Ricavo la provincia dell'officina 
SELECT SiglaProvincia INTO v_ProvinciaOfficina 
FROM Comune 
WHERE CodiceIstat_Comune = ( 
SELECT CodiceIstat_Comune 
FROM Attivita 
WHERE PIVA_Attivita = v_OfficinaAttuale 
); -- Verifica se l'officina convenzionata si trova nella stessa provincia della sede attuale 
IF v_ProvinciaOfficina <> v_ProvinciaSede THEN 
RAISE_APPLICATION_ERROR(-20002, 'L''officina convenzionata non si trova nella 
stessa provincia della sede attuale.'); 
END IF; -- Registra l'intervento di manutenzione 
INSERT INTO Manutenzione (DataInizioMan, DataFineMan, Costo, Targa, 
PIVA_Officina) 
VALUES (p_DataInizioMan, p_DataFineMan, p_Costo, p_Targa, v_OfficinaAttuale); 
COMMIT; 
DBMS_OUTPUT.PUT_LINE('Intervento di manutenzione registrato con successo.'); 
EXCEPTION 
WHEN OTHERS THEN 
ROLLBACK; 
DBMS_OUTPUT.PUT_LINE('Errore durante la registrazione dell''intervento di 
manutenzione: ' || SQLERRM); 
END;

CREATE OR REPLACE PROCEDURE consegna_anticipata_sinistro( 
p_Targa IN Veicolo.Targa%TYPE, 
p_DataSinistro IN Sinistro.DataSinistro%TYPE, 
p_StimaDanni IN Sinistro.StimaDanni%TYPE, 
p_DanniEffettivi IN Sinistro.DanniEffettivi%TYPE, 
p_PIVA_Sede IN Attivita.PIVA_Attivita%TYPE 
) AS 
v_Data_Consegna DATE; 
v_Data_Fine DATE; 
v_ConsegnaCount NUMBER; 
v_SinistroCount NUMBER; 
BEGIN -- Registra la consegna anticipata del veicolo 
v_Data_Consegna := SYSDATE; 
v_Data_Fine := SYSDATE + 7; 
INSERT INTO Consegna (Data_Consegna, PIVA_Sede, Data_Ritiro) 
VALUES (v_Data_Consegna, p_PIVA_Sede, (SELECT MAX(Data_Ritiro) FROM Ritiro 
WHERE Targa = p_Targa)); 
SELECT COUNT(*) INTO v_ConsegnaCount 
FROM Consegna 
WHERE Data_Consegna = v_Data_Consegna; 
IF v_ConsegnaCount = 0 THEN 
DBMS_OUTPUT.PUT_LINE('Errore nell''inserimento della consegna anticipata'); 
RETURN; -- Termina la procedura 
ELSE 
DBMS_OUTPUT.PUT_LINE('Consegna anticipata registrata con successo.'); 
END IF; -- Registra il sinistro 
INSERT INTO Sinistro (DataSinistro, StimaDanni, DanniEffettivi, Data_Consegna) 
VALUES (p_DataSinistro, p_StimaDanni, p_DanniEffettivi, v_Data_Consegna); 
SELECT COUNT(*) INTO v_SinistroCount 
FROM Sinistro 
WHERE DataSinistro = p_DataSinistro; 
IF v_SinistroCount = 0 THEN 
DBMS_OUTPUT.PUT_LINE('Errore nell''inserimento del sinistro'); 
RETURN; -- Termina la procedura 
ELSE 
DBMS_OUTPUT.PUT_LINE('Sinistro registrato con successo.'); 
END IF; -- Registra un evento di manutenzione con costo uguale ai danni effettivi del sinistro registra_manutenzione(p_Targa, v_Data_Consegna, v_Data_Fine, p_DanniEffettivi, p_PIVA_Sede); 
COMMIT; 
EXCEPTION 
WHEN OTHERS THEN 
ROLLBACK; 
DBMS_OUTPUT.PUT_LINE('Errore durante la registrazione della consegna anticipata 
e del sinistro: ' || SQLERRM); 
END;

CREATE VIEW Vista_SediperProvincia AS
SELECT a.numerotelefonoa, a.via, c.nomecomune
FROM
	Attivita a JOIN Comune c ON a.codiceistat_comune = c.codiceistat_comune
WHERE
	(a.Discriminante = 's' or a.Discriminante = 'S')
	AND c.siglaprovincia = 'SIGLA_PROVINCIA';
    
CREATE VIEW Vista_InfoFatture AS
SELECT f.numerofattura, f.datafattura, f.importofattura, p.cf_cliente, p.nomemodello, p.annomodello
FROM
	Fattura f JOIN Prenotazione p ON f.DataPrenotazione = p.DataPrenotazione
	JOIN Modello m ON (p.NomeModello = m.NomeModello AND p.AnnoModello = m.AnnoModello)
	JOIN Ritiro r ON r.DataPrenotazione = p.DataPrenotazione
	JOIN Attivita a ON r.piva_sede = a.piva_attivita
WHERE
	(a.Discriminante = 's' or a.Discriminante = 'S')
	AND a.PIVA_Attivita = 'PIVA_SEDE';
    
CREATE OR REPLACE VIEW Vista_EntrateUsciteMensili AS
SELECT
	TO_CHAR(F.DataFattura, 'YYYY-MM') AS Mese, R.PIVA_Sede,
	SUM(F.ImportoFattura) AS Entrata_Mensile,
	(
		SELECT COALESCE(SUM(M.Costo), 0)
		FROM Manutenzione M
		JOIN Veicolo V ON M.Targa = V.Targa
		JOIN Ritiro R2 ON V.Targa = R2.Targa
		WHERE TO_CHAR(F.DataFattura, 'YYYY-MM') = TO_CHAR(M.DataInizioMan, 'YYYY- MM')
			AND R.PIVA_Sede = R2.PIVA_Sede
    ) AS Uscita_Mensile,
	SUM(F.ImportoFattura) - (
		SELECT COALESCE(SUM(M.Costo), 0)
		FROM Manutenzione M
		JOIN Veicolo V ON M.Targa = V.Targa
		JOIN Ritiro R2 ON V.Targa = R2.Targa
		WHERE TO_CHAR(F.DataFattura, 'YYYY-MM') = TO_CHAR(M.DataInizioMan, 'YYYY- MM')
			AND R.PIVA_Sede = R2.PIVA_Sede
    ) AS Ricavo_Mensile
FROM Fattura F
JOIN Prenotazione P ON F.DataPrenotazione = P.DataPrenotazione
JOIN Ritiro R ON P.DataPrenotazione = R.DataPrenotazione
JOIN Veicolo V ON R.Targa = V.Targa
JOIN Attivita A ON R.PIVA_Sede = A.PIVA_Attivita
GROUP BY
	TO_CHAR(F.DataFattura, 'YYYY-MM'),
	R.PIVA_Sede;

SELECT * FROM Vista_EntrateUsciteMensili WHERE Mese = 'YYYY-MM' AND piva_sede =
'PIVA_SEDE';

CREATE OR REPLACE VIEW Vista_EntrateUsciteGiornaliere AS
SELECT TO_CHAR(TRUNC(COALESCE(c.DataManutenzione, e.Data)), 'YYYY-MM-DD') AS Data,
		COALESCE(c.PIVA_Sede, e.PIVA_Sede) AS PIVA_Sede,
		SUM(COALESCE(e.Entrate, 0)) AS Entrate,
		SUM(COALESCE(c.Uscite, 0)) AS Uscite,
		SUM(COALESCE(e.Entrate, 0) - COALESCE(c.Uscite, 0)) AS Differenza
FROM
	(SELECT m.DataInizioMan AS DataManutenzione, c.PIVA_Sede,
		SUM(m.Costo) AS Uscite
	FROM Manutenzione m
	JOIN Veicolo v ON m.Targa = v.Targa
	JOIN Ritiro r ON v.Targa = r.Targa AND r.Data_Ritiro = (SELECT MAX(Data_Ritiro)
FROM Ritiro WHERE Data_Ritiro <= m.DataInizioMan)
	JOIN Consegna c ON r.Data_Ritiro = c.Data_Ritiro
	GROUP BY m.DataInizioMan, c.PIVA_Sede) c
FULL OUTER JOIN
	(SELECT R.Data_Ritiro AS Data,
		R.PIVA_Sede AS PIVA_Sede,
		SUM(F.ImportoFattura) AS Entrate
	FROM Ritiro R
	LEFT JOIN Prenotazione P ON R.DataPrenotazione = P.DataPrenotazione
	LEFT JOIN Fattura F ON P.DataPrenotazione = F.DataPrenotazione
	GROUP BY R.Data_Ritiro, R.PIVA_Sede) e
ON c.DataManutenzione = e.Data AND c.PIVA_Sede = e.PIVA_Sede
GROUP BY TO_CHAR(TRUNC(COALESCE(c.DataManutenzione, e.Data)), 'YYYY-MM-DD'),
COALESCE(c.PIVA_Sede, e.PIVA_Sede);

SELECT * FROM Vista_EntrateUsciteGiornaliere WHERE Data = 'YYYY-MM-DD' AND
PIVA_Sede ='PIVA_SEDE';

CREATE USER Cliente;
GRANT CONNECT, CREATE SESSION TO Cliente;
GRANT SELECT ON Modello TO Cliente;
GRANT SELECT ON Attivita TO Cliente;
GRANT SELECT ON Categoria TO Cliente;
GRANT SELECT ON Marca TO Cliente;

CREATE USER Impiegato IDENTIFIED BY impiegato_pw;
GRANT CONNECT, CREATE SESSION TO Impiegato;
GRANT ALL ON Agenzia_Assicurativa TO Impiegato;
GRANT ALL ON Prenotazione TO Impiegato;
GRANT ALL ON Cliente TO Impiegato;
GRANT ALL ON Modello TO Impiegato;
GRANT ALL ON Contratto_Assicurativo TO Impiegato;
GRANT ALL ON Fattura TO Impiegato;
GRANT ALL ON Veicolo TO Impiegato;
GRANT ALL ON Manutenzione TO Impiegato;
GRANT ALL ON Ritiro TO Impiegato;
GRANT ALL ON Consegna TO Impiegato;
GRANT ALL ON Sinistro TO Impiegato;
-- garantiamo la select su tutte le tabelle del DB
GRANT SELECT ANY TABLE TO Impiegato;
-- consentiamo l'secuzione delle procedure
GRANT EXECUTE ON inserisci_prenotazione TO Impiegato;
GRANT EXECUTE ON verifica_disponibilita TO Impiegato;
GRANT EXECUTE ON consegna_anticipata_sinistro TO Impiegato;
GRANT EXECUTE ON registra_manutenzione TO Impiegato;
GRANT EXECUTE ON verifica_assicurazioni TO Impiegato;
GRANT EXECUTE ON media_noleggio_categoria TO Impiegato;
GRANT EXECUTE ON marca_piu_noleggiata TO Impiegato;

CREATE USER Responsabile IDENTIFIED BY responsabile_pw;
GRANT CONNECT, CREATE SESSION TO Responsabile;
GRANT SELECT ON Fattura TO Responsabile;
GRANT SELECT ON Manutenzione TO Responsabile;
GRANT SELECT ON Contratto_Assicurativo TO Responsabile;
GRANT SELECT ON Veicolo TO Responsabile;

CREATE USER Imprenditore IDENTIFIED BY imprenditore_pw;
GRANT CONNECT, CREATE SESSION TO Imprenditore;
GRANT ALL ON Marca TO Imprenditore;
GRANT ALL ON Categoria TO Imprenditore;
GRANT ALL ON Tipo_Assicurazione TO Imprenditore;
GRANT ALL ON Attivita TO Imprenditore;
-- garantiamo la select su tutte le tabelle del DB
GRANT SELECT ANY TABLE TO Imprenditore;

CREATE OR REPLACE PROCEDURE CalcolaRicavoMensile AS
	v_data_inizio DATE;
	v_data_fine DATE;
	v_entrate NUMBER(10, 2);
	v_uscite NUMBER(10, 2);
	v_ricavo NUMBER(10, 2);
BEGIN
	-- Imposta la data di inizio e di fine per il calcolo mensile
	v_data_inizio := TRUNC(SYSDATE, 'MM'); -- primo giorno del mese
	v_data_fine := LAST_DAY(v_data_inizio);-- ultimo giorno del mese
	-- Calcola le entrate per il mese corrente
	SELECT SUM(ImportoFattura) INTO v_entrate
	FROM Fattura
	WHERE DataFattura >= v_data_inizio
		AND DataFattura <= v_data_fine;
	-- Calcola le uscite per il mese corrente
	SELECT SUM(Costo) INTO v_uscite
	FROM Manutenzione
	WHERE DataInizioMan >= v_data_inizio
		AND DataInizioMan <= v_data_fine;
    -- Calcola il ricavo come differenza tra entrate e uscite
	v_ricavo := v_entrate - v_uscite;
	-- Mostra i risultati
	DBMS_OUTPUT.PUT_LINE('ENTRATE: ' || v_entrate);
	DBMS_OUTPUT.PUT_LINE('USCITE: ' || v_uscite);
	DBMS_OUTPUT.PUT_LINE('RICAVO: ' || v_ricavo);
END;

BEGIN
	DBMS_SCHEDULER.CREATE_JOB (
		job_name => 'Calcola_Ricavo_Mensile',
		job_type => 'STORED_PROCEDURE',
		job_action => 'CalcolaRicavoMensile',
		start_date => TRUNC(SYSDATE, 'MM') + INTERVAL '1' MONTH,
		-- Inizio del prossimo mese
		repeat_interval => 'FREQ=MONTHLY;BYMONTHDAY=-1',
		-- Ultimo giorno del mese
		enabled => TRUE,
		comments => 'Resoconto mensile di entrate ed uscite'
	);
END;