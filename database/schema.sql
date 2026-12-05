--
-- PostgreSQL database dump
--

\restrict fFsn13kJ5WLbdZKGFubdfKdnxLFpD15DhsX1D64RkLw8KdxQC4ulcHNrtEWRskw

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: barinak; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.barinak (
    barinak_id integer NOT NULL,
    ad character varying(100) NOT NULL,
    adres character varying(255) NOT NULL,
    kapasite integer NOT NULL,
    CONSTRAINT barinak_kapasite_check CHECK ((kapasite > 0))
);


--
-- Name: barinak_barinak_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.barinak ALTER COLUMN barinak_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.barinak_barinak_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: basvuru; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.basvuru (
    basvuru_id integer NOT NULL,
    hayvan_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    degerlendiren_id integer,
    tarih timestamp without time zone DEFAULT now() NOT NULL,
    durum character varying(20) DEFAULT 'Beklemede'::character varying NOT NULL,
    CONSTRAINT basvuru_durum_check CHECK (((durum)::text = ANY ((ARRAY['Beklemede'::character varying, 'Onaylandı'::character varying, 'Reddedildi'::character varying])::text[]))),
    CONSTRAINT chk_degerlendiren CHECK ((((durum)::text = 'Beklemede'::text) OR (degerlendiren_id IS NOT NULL)))
);


--
-- Name: basvuru_basvuru_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.basvuru ALTER COLUMN basvuru_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.basvuru_basvuru_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: cins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cins (
    cins_id integer NOT NULL,
    tur_id integer NOT NULL,
    ad character varying(50) NOT NULL
);


--
-- Name: cins_cins_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.cins ALTER COLUMN cins_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.cins_cins_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: hayvan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hayvan (
    hayvan_id integer NOT NULL,
    barinak_id integer NOT NULL,
    cins_id integer NOT NULL,
    ad character varying(50) NOT NULL,
    cinsiyet character(1) NOT NULL,
    dogum_tarihi date,
    durum character varying(20) DEFAULT 'Sahiplendirilebilir'::character varying NOT NULL,
    CONSTRAINT hayvan_cinsiyet_check CHECK ((cinsiyet = ANY (ARRAY['E'::bpchar, 'D'::bpchar]))),
    CONSTRAINT hayvan_durum_check CHECK (((durum)::text = ANY ((ARRAY['Sahiplendirilebilir'::character varying, 'Tedavide'::character varying, 'Başvuruda'::character varying, 'Sahiplendirildi'::character varying])::text[])))
);


--
-- Name: hayvan_durum_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hayvan_durum_log (
    log_id integer NOT NULL,
    hayvan_id integer NOT NULL,
    eski_durum character varying(20),
    yeni_durum character varying(20) NOT NULL,
    degisim_zamani timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: hayvan_durum_log_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.hayvan_durum_log ALTER COLUMN log_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hayvan_durum_log_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: hayvan_foto; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hayvan_foto (
    foto_id integer NOT NULL,
    hayvan_id integer NOT NULL,
    url character varying(500) NOT NULL
);


--
-- Name: hayvan_foto_foto_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.hayvan_foto ALTER COLUMN foto_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hayvan_foto_foto_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: hayvan_hayvan_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.hayvan ALTER COLUMN hayvan_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hayvan_hayvan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: kullanici; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kullanici (
    kullanici_id integer NOT NULL,
    rol_id integer NOT NULL,
    email character varying(255) NOT NULL,
    sifre_hash character varying(255) NOT NULL,
    ad character varying(50) NOT NULL,
    soyad character varying(50) NOT NULL,
    telefon character varying(20),
    CONSTRAINT chk_email_format CHECK (((email)::text ~~ '%_@_%.__%'::text)),
    CONSTRAINT chk_email_kucuk CHECK (((email)::text = lower((email)::text)))
);


--
-- Name: kullanici_kullanici_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.kullanici ALTER COLUMN kullanici_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.kullanici_kullanici_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: personel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.personel (
    kullanici_id integer NOT NULL,
    barinak_id integer NOT NULL,
    gorev character varying(50) NOT NULL
);


--
-- Name: rol; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rol (
    rol_id integer NOT NULL,
    ad character varying(30) NOT NULL
);


--
-- Name: rol_rol_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.rol ALTER COLUMN rol_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.rol_rol_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: saglik_kaydi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.saglik_kaydi (
    kayit_id integer NOT NULL,
    hayvan_id integer NOT NULL,
    tarih date DEFAULT CURRENT_DATE NOT NULL,
    tip character varying(20) NOT NULL,
    aciklama text,
    CONSTRAINT saglik_kaydi_tip_check CHECK (((tip)::text = ANY ((ARRAY['Aşı'::character varying, 'Muayene'::character varying, 'Tedavi'::character varying, 'Ameliyat'::character varying])::text[])))
);


--
-- Name: saglik_kaydi_kayit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.saglik_kaydi ALTER COLUMN kayit_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.saglik_kaydi_kayit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tur; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tur (
    tur_id integer NOT NULL,
    ad character varying(30) NOT NULL
);


--
-- Name: tur_tur_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tur ALTER COLUMN tur_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tur_tur_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: barinak barinak_ad_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.barinak
    ADD CONSTRAINT barinak_ad_key UNIQUE (ad);


--
-- Name: barinak barinak_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.barinak
    ADD CONSTRAINT barinak_pkey PRIMARY KEY (barinak_id);


--
-- Name: basvuru basvuru_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.basvuru
    ADD CONSTRAINT basvuru_pkey PRIMARY KEY (basvuru_id);


--
-- Name: cins cins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cins
    ADD CONSTRAINT cins_pkey PRIMARY KEY (cins_id);


--
-- Name: hayvan_durum_log hayvan_durum_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hayvan_durum_log
    ADD CONSTRAINT hayvan_durum_log_pkey PRIMARY KEY (log_id);


--
-- Name: hayvan_foto hayvan_foto_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hayvan_foto
    ADD CONSTRAINT hayvan_foto_pkey PRIMARY KEY (foto_id);


--
-- Name: hayvan hayvan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hayvan
    ADD CONSTRAINT hayvan_pkey PRIMARY KEY (hayvan_id);


--
-- Name: kullanici kullanici_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_email_key UNIQUE (email);


--
-- Name: kullanici kullanici_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_pkey PRIMARY KEY (kullanici_id);


--
-- Name: personel personel_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personel
    ADD CONSTRAINT personel_pkey PRIMARY KEY (kullanici_id);


--
-- Name: rol rol_ad_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_ad_key UNIQUE (ad);


--
-- Name: rol rol_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_pkey PRIMARY KEY (rol_id);


--
-- Name: saglik_kaydi saglik_kaydi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.saglik_kaydi
    ADD CONSTRAINT saglik_kaydi_pkey PRIMARY KEY (kayit_id);


--
-- Name: tur tur_ad_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tur
    ADD CONSTRAINT tur_ad_key UNIQUE (ad);


--
-- Name: tur tur_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tur
    ADD CONSTRAINT tur_pkey PRIMARY KEY (tur_id);


--
-- Name: cins uq_cins_tur_ad; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cins
    ADD CONSTRAINT uq_cins_tur_ad UNIQUE (tur_id, ad);


--
-- Name: hayvan_foto uq_hayvan_foto; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hayvan_foto
    ADD CONSTRAINT uq_hayvan_foto UNIQUE (hayvan_id, url);


--
-- Name: idx_basvuru_degerlendiren; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_basvuru_degerlendiren ON public.basvuru USING btree (degerlendiren_id);


--
-- Name: idx_basvuru_hayvan; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_basvuru_hayvan ON public.basvuru USING btree (hayvan_id);


--
-- Name: idx_basvuru_kullanici; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_basvuru_kullanici ON public.basvuru USING btree (kullanici_id);


--
-- Name: idx_cins_tur; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cins_tur ON public.cins USING btree (tur_id);


--
-- Name: idx_hayvan_barinak; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hayvan_barinak ON public.hayvan USING btree (barinak_id);


--
-- Name: idx_hayvan_cins; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hayvan_cins ON public.hayvan USING btree (cins_id);


--
-- Name: idx_kullanici_rol; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_kullanici_rol ON public.kullanici USING btree (rol_id);


--
-- Name: idx_log_hayvan; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_hayvan ON public.hayvan_durum_log USING btree (hayvan_id);


--
-- Name: idx_personel_barinak; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_personel_barinak ON public.personel USING btree (barinak_id);


--
-- Name: idx_saglik_hayvan; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_saglik_hayvan ON public.saglik_kaydi USING btree (hayvan_id);


--
-- Name: uq_basvuru_tek_bekleyen; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_basvuru_tek_bekleyen ON public.basvuru USING btree (hayvan_id, kullanici_id) WHERE ((durum)::text = 'Beklemede'::text);


--
-- Name: uq_basvuru_tek_onay; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_basvuru_tek_onay ON public.basvuru USING btree (hayvan_id) WHERE ((durum)::text = 'Onaylandı'::text);


--
-- Name: basvuru basvuru_degerlendiren_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.basvuru
    ADD CONSTRAINT basvuru_degerlendiren_id_fkey FOREIGN KEY (degerlendiren_id) REFERENCES public.personel(kullanici_id) ON DELETE RESTRICT;


--
-- Name: basvuru basvuru_hayvan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.basvuru
    ADD CONSTRAINT basvuru_hayvan_id_fkey FOREIGN KEY (hayvan_id) REFERENCES public.hayvan(hayvan_id) ON DELETE RESTRICT;


--
-- Name: basvuru basvuru_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.basvuru
    ADD CONSTRAINT basvuru_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanici(kullanici_id) ON DELETE RESTRICT;


--
-- Name: cins cins_tur_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cins
    ADD CONSTRAINT cins_tur_id_fkey FOREIGN KEY (tur_id) REFERENCES public.tur(tur_id) ON DELETE RESTRICT;


--
-- Name: hayvan hayvan_barinak_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hayvan
    ADD CONSTRAINT hayvan_barinak_id_fkey FOREIGN KEY (barinak_id) REFERENCES public.barinak(barinak_id) ON DELETE RESTRICT;


--
-- Name: hayvan hayvan_cins_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hayvan
    ADD CONSTRAINT hayvan_cins_id_fkey FOREIGN KEY (cins_id) REFERENCES public.cins(cins_id) ON DELETE RESTRICT;


--
-- Name: hayvan_durum_log hayvan_durum_log_hayvan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hayvan_durum_log
    ADD CONSTRAINT hayvan_durum_log_hayvan_id_fkey FOREIGN KEY (hayvan_id) REFERENCES public.hayvan(hayvan_id) ON DELETE CASCADE;


--
-- Name: hayvan_foto hayvan_foto_hayvan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hayvan_foto
    ADD CONSTRAINT hayvan_foto_hayvan_id_fkey FOREIGN KEY (hayvan_id) REFERENCES public.hayvan(hayvan_id) ON DELETE CASCADE;


--
-- Name: kullanici kullanici_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_rol_id_fkey FOREIGN KEY (rol_id) REFERENCES public.rol(rol_id) ON DELETE RESTRICT;


--
-- Name: personel personel_barinak_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personel
    ADD CONSTRAINT personel_barinak_id_fkey FOREIGN KEY (barinak_id) REFERENCES public.barinak(barinak_id) ON DELETE RESTRICT;


--
-- Name: personel personel_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personel
    ADD CONSTRAINT personel_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanici(kullanici_id) ON DELETE CASCADE;


--
-- Name: saglik_kaydi saglik_kaydi_hayvan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.saglik_kaydi
    ADD CONSTRAINT saglik_kaydi_hayvan_id_fkey FOREIGN KEY (hayvan_id) REFERENCES public.hayvan(hayvan_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict fFsn13kJ5WLbdZKGFubdfKdnxLFpD15DhsX1D64RkLw8KdxQC4ulcHNrtEWRskw

