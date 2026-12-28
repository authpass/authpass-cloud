--
-- PostgreSQL database dump
--

\restrict FGgpPVC2shsXQ85YfZ9biA3rml7N8SBE7YVM0k5O1uxnKplAjitGIrqVIaSZlC2

-- Dumped from database version 18.7 (Debian 18.7-1.pgdg12+5)
-- Dumped by pg_dump version 18.7 (Debian 18.7-1.pgdg12+5)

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

--
-- Name: authtokenstatus; Type: TYPE; Schema: public; Owner: authpass
--

CREATE TYPE public.authtokenstatus AS ENUM (
    'created',
    'active',
    'disabled'
);


ALTER TYPE public.authtokenstatus OWNER TO authpass;

--
-- Name: version_significance; Type: TYPE; Schema: public; Owner: authpass
--

CREATE TYPE public.version_significance AS ENUM (
    'firstOfHour',
    'firstOfDay',
    'firstOfWeek',
    'firstOfMonth',
    'firstOfQuarter',
    'firstOfYear',
    'firstVersion'
);


ALTER TYPE public.version_significance OWNER TO authpass;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: auth_token; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.auth_token (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token character varying NOT NULL,
    status public.authtokenstatus NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    user_agent character varying NOT NULL,
    last_used_at timestamp with time zone,
    ended_at timestamp with time zone,
    with_code boolean DEFAULT false NOT NULL,
    is_lost boolean DEFAULT false NOT NULL
);


ALTER TABLE public.auth_token OWNER TO authpass;

--
-- Name: authpass_migration; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.authpass_migration (
    id integer NOT NULL,
    applied_at timestamp without time zone NOT NULL,
    version integer NOT NULL,
    version_code character varying NOT NULL
);


ALTER TABLE public.authpass_migration OWNER TO authpass;

--
-- Name: authpass_migration_id_seq; Type: SEQUENCE; Schema: public; Owner: authpass
--

CREATE SEQUENCE public.authpass_migration_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.authpass_migration_id_seq OWNER TO authpass;

--
-- Name: authpass_migration_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: authpass
--

ALTER SEQUENCE public.authpass_migration_id_seq OWNED BY public.authpass_migration.id;


--
-- Name: email_mailbox; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.email_mailbox (
    id uuid NOT NULL,
    address character varying NOT NULL,
    label character varying NOT NULL,
    client_entry_uuid character varying NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp without time zone,
    disabled_at timestamp without time zone,
    hidden_at timestamp without time zone
);


ALTER TABLE public.email_mailbox OWNER TO authpass;

--
-- Name: email_message; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.email_message (
    id uuid NOT NULL,
    mailbox_id uuid NOT NULL,
    message text NOT NULL,
    size integer NOT NULL,
    sender character varying NOT NULL,
    subject character varying(200) NOT NULL,
    read_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp without time zone
);


ALTER TABLE public.email_message OWNER TO authpass;

--
-- Name: filecloud_attachment; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.filecloud_attachment (
    id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    user_id uuid NOT NULL,
    name character varying NOT NULL,
    bytes bytea NOT NULL,
    length integer NOT NULL,
    unsaved boolean DEFAULT false NOT NULL,
    deleted_at timestamp without time zone
);


ALTER TABLE public.filecloud_attachment OWNER TO authpass;

--
-- Name: filecloud_attachment_touch; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.filecloud_attachment_touch (
    attachment_id uuid NOT NULL,
    user_id uuid NOT NULL,
    file_id uuid NOT NULL,
    touch_at timestamp without time zone NOT NULL,
    unlink_at timestamp without time zone
);


ALTER TABLE public.filecloud_attachment_touch OWNER TO authpass;

--
-- Name: filecloud_attachment_usage; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.filecloud_attachment_usage (
    content_id uuid NOT NULL,
    attachment_id uuid NOT NULL,
    in_use boolean NOT NULL
);


ALTER TABLE public.filecloud_attachment_usage OWNER TO authpass;

--
-- Name: filecloud_file; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.filecloud_file (
    id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    user_id uuid NOT NULL,
    name character varying NOT NULL,
    last_content_id uuid NOT NULL,
    owner_token character varying NOT NULL,
    deleted_at timestamp without time zone,
    last_content_count integer NOT NULL,
    last_access_at timestamp without time zone NOT NULL
);


ALTER TABLE public.filecloud_file OWNER TO authpass;

--
-- Name: filecloud_file_content; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.filecloud_file_content (
    id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    file_id uuid NOT NULL,
    user_id uuid NOT NULL,
    bytes bytea NOT NULL,
    length integer NOT NULL,
    version_significance public.version_significance,
    content_count integer NOT NULL,
    attachments_known boolean DEFAULT false NOT NULL
);


ALTER TABLE public.filecloud_file_content OWNER TO authpass;

--
-- Name: filecloud_log; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.filecloud_log (
    id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    log_body jsonb NOT NULL
);


ALTER TABLE public.filecloud_log OWNER TO authpass;

--
-- Name: filecloud_token; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.filecloud_token (
    token character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    file_id uuid NOT NULL,
    token_type character varying DEFAULT 'creator'::character varying NOT NULL,
    label character varying DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.filecloud_token OWNER TO authpass;

--
-- Name: sent_email; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.sent_email (
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    recipient_hash character varying NOT NULL,
    sender_hash character varying
);


ALTER TABLE public.sent_email OWNER TO authpass;

--
-- Name: sign_in; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.sign_in (
    secret_hash character varying NOT NULL,
    link_id character varying NOT NULL,
    email_hash character varying NOT NULL,
    email_address character varying,
    code character varying,
    wrong_tries integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    ended_at timestamp with time zone,
    purpose character varying DEFAULT 'signIn'::character varying NOT NULL,
    user_id uuid
);


ALTER TABLE public.sign_in OWNER TO authpass;

--
-- Name: sign_in_wrong_tries; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.sign_in_wrong_tries (
    email_hash character varying NOT NULL,
    wrong_tries integer NOT NULL,
    last_at timestamp with time zone NOT NULL
);


ALTER TABLE public.sign_in_wrong_tries OWNER TO authpass;

--
-- Name: user; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public."user" (
    id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp without time zone,
    deleted_by character varying
);


ALTER TABLE public."user" OWNER TO authpass;

--
-- Name: user_account_deletion; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.user_account_deletion (
    user_id uuid NOT NULL,
    auth_token_id uuid,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    closes_at timestamp with time zone NOT NULL,
    closed_at timestamp with time zone,
    language character varying
);


ALTER TABLE public.user_account_deletion OWNER TO authpass;

--
-- Name: user_email; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.user_email (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    email_address character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    confirmed_at timestamp without time zone
);


ALTER TABLE public.user_email OWNER TO authpass;

--
-- Name: user_email_change; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.user_email_change (
    user_id uuid NOT NULL,
    email_address character varying NOT NULL,
    auth_token_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    changes_at timestamp with time zone NOT NULL
);


ALTER TABLE public.user_email_change OWNER TO authpass;

--
-- Name: user_email_confirm; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.user_email_confirm (
    email_id uuid NOT NULL,
    token character varying NOT NULL,
    auth_token_id uuid,
    confirmed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    purpose character varying DEFAULT 'signIn'::character varying NOT NULL
);


ALTER TABLE public.user_email_confirm OWNER TO authpass;

--
-- Name: website; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.website (
    id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    best_image_id uuid,
    url character varying NOT NULL,
    url_canonical character varying NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    error_code character varying
);


ALTER TABLE public.website OWNER TO authpass;

--
-- Name: website_image; Type: TABLE; Schema: public; Owner: authpass
--

CREATE TABLE public.website_image (
    id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    website_id uuid NOT NULL,
    url character varying NOT NULL,
    mime_type character varying NOT NULL,
    bytes bytea NOT NULL,
    width integer NOT NULL,
    height integer NOT NULL,
    brightness double precision NOT NULL,
    image_type character varying NOT NULL,
    original_byte_length integer,
    filename character varying NOT NULL
);


ALTER TABLE public.website_image OWNER TO authpass;

--
-- Name: authpass_migration id; Type: DEFAULT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.authpass_migration ALTER COLUMN id SET DEFAULT nextval('public.authpass_migration_id_seq'::regclass);


--
-- Name: auth_token auth_token_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.auth_token
    ADD CONSTRAINT auth_token_pkey PRIMARY KEY (id);


--
-- Name: auth_token auth_token_token_key; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.auth_token
    ADD CONSTRAINT auth_token_token_key UNIQUE (token);


--
-- Name: authpass_migration authpass_migration_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.authpass_migration
    ADD CONSTRAINT authpass_migration_pkey PRIMARY KEY (id);


--
-- Name: email_mailbox email_mailbox_address_key; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.email_mailbox
    ADD CONSTRAINT email_mailbox_address_key UNIQUE (address);


--
-- Name: email_mailbox email_mailbox_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.email_mailbox
    ADD CONSTRAINT email_mailbox_pkey PRIMARY KEY (id);


--
-- Name: email_message email_message_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.email_message
    ADD CONSTRAINT email_message_pkey PRIMARY KEY (id);


--
-- Name: filecloud_attachment filecloud_attachment_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment
    ADD CONSTRAINT filecloud_attachment_pkey PRIMARY KEY (id);


--
-- Name: filecloud_attachment_touch filecloud_attachment_touch_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment_touch
    ADD CONSTRAINT filecloud_attachment_touch_pkey PRIMARY KEY (attachment_id, user_id, file_id);


--
-- Name: filecloud_attachment_usage filecloud_attachment_usage_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment_usage
    ADD CONSTRAINT filecloud_attachment_usage_pkey PRIMARY KEY (content_id, attachment_id);


--
-- Name: filecloud_file_content filecloud_file_content_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_file_content
    ADD CONSTRAINT filecloud_file_content_pkey PRIMARY KEY (id);


--
-- Name: filecloud_file filecloud_file_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_file
    ADD CONSTRAINT filecloud_file_pkey PRIMARY KEY (id);


--
-- Name: filecloud_log filecloud_log_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_log
    ADD CONSTRAINT filecloud_log_pkey PRIMARY KEY (id);


--
-- Name: filecloud_token filecloud_token_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_token
    ADD CONSTRAINT filecloud_token_pkey PRIMARY KEY (token);


--
-- Name: sign_in sign_in_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.sign_in
    ADD CONSTRAINT sign_in_pkey PRIMARY KEY (secret_hash);


--
-- Name: sign_in_wrong_tries sign_in_wrong_tries_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.sign_in_wrong_tries
    ADD CONSTRAINT sign_in_wrong_tries_pkey PRIMARY KEY (email_hash);


--
-- Name: user_account_deletion user_account_deletion_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_account_deletion
    ADD CONSTRAINT user_account_deletion_pkey PRIMARY KEY (user_id);


--
-- Name: user_email_change user_email_change_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email_change
    ADD CONSTRAINT user_email_change_pkey PRIMARY KEY (user_id);


--
-- Name: user_email_confirm user_email_confirm_token_key; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email_confirm
    ADD CONSTRAINT user_email_confirm_token_key UNIQUE (token);


--
-- Name: user_email user_email_email_address_key; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email
    ADD CONSTRAINT user_email_email_address_key UNIQUE (email_address);


--
-- Name: user_email user_email_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email
    ADD CONSTRAINT user_email_pkey PRIMARY KEY (id);


--
-- Name: user user_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public."user"
    ADD CONSTRAINT user_pkey PRIMARY KEY (id);


--
-- Name: website_image website_image_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.website_image
    ADD CONSTRAINT website_image_pkey PRIMARY KEY (id);


--
-- Name: website website_pkey; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.website
    ADD CONSTRAINT website_pkey PRIMARY KEY (id);


--
-- Name: website website_url_key; Type: CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.website
    ADD CONSTRAINT website_url_key UNIQUE (url);


--
-- Name: auth_token_user_id_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX auth_token_user_id_idx ON public.auth_token USING btree (user_id);


--
-- Name: filecloud_attachment_usage_attachment_id_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX filecloud_attachment_usage_attachment_id_idx ON public.filecloud_attachment_usage USING btree (attachment_id);


--
-- Name: filecloud_attachment_user_id_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX filecloud_attachment_user_id_idx ON public.filecloud_attachment USING btree (user_id);


--
-- Name: filecloud_log_created_at_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX filecloud_log_created_at_idx ON public.filecloud_log USING btree (created_at);


--
-- Name: mailbox_address; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX mailbox_address ON public.email_mailbox USING btree (address);


--
-- Name: sent_email_created_at_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX sent_email_created_at_idx ON public.sent_email USING btree (created_at);


--
-- Name: sent_email_recipient_hash_created_at_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX sent_email_recipient_hash_created_at_idx ON public.sent_email USING btree (recipient_hash, created_at);


--
-- Name: sent_email_sender_hash_created_at_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX sent_email_sender_hash_created_at_idx ON public.sent_email USING btree (sender_hash, created_at);


--
-- Name: sign_in_created_at_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX sign_in_created_at_idx ON public.sign_in USING btree (created_at);


--
-- Name: user_email_change_email_address_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX user_email_change_email_address_idx ON public.user_email_change USING btree (email_address);


--
-- Name: website_url_canonical_idx; Type: INDEX; Schema: public; Owner: authpass
--

CREATE INDEX website_url_canonical_idx ON public.website USING btree (url_canonical);


--
-- Name: auth_token auth_token_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.auth_token
    ADD CONSTRAINT auth_token_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: email_mailbox email_mailbox_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.email_mailbox
    ADD CONSTRAINT email_mailbox_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: email_message email_message_mailbox_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.email_message
    ADD CONSTRAINT email_message_mailbox_id_fkey FOREIGN KEY (mailbox_id) REFERENCES public.email_mailbox(id);


--
-- Name: filecloud_attachment_touch filecloud_attachment_touch_attachment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment_touch
    ADD CONSTRAINT filecloud_attachment_touch_attachment_id_fkey FOREIGN KEY (attachment_id) REFERENCES public.filecloud_attachment(id);


--
-- Name: filecloud_attachment_touch filecloud_attachment_touch_file_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment_touch
    ADD CONSTRAINT filecloud_attachment_touch_file_id_fkey FOREIGN KEY (file_id) REFERENCES public.filecloud_file(id);


--
-- Name: filecloud_attachment_touch filecloud_attachment_touch_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment_touch
    ADD CONSTRAINT filecloud_attachment_touch_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: filecloud_attachment_usage filecloud_attachment_usage_attachment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment_usage
    ADD CONSTRAINT filecloud_attachment_usage_attachment_id_fkey FOREIGN KEY (attachment_id) REFERENCES public.filecloud_attachment(id) ON DELETE CASCADE;


--
-- Name: filecloud_attachment_usage filecloud_attachment_usage_content_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment_usage
    ADD CONSTRAINT filecloud_attachment_usage_content_id_fkey FOREIGN KEY (content_id) REFERENCES public.filecloud_file_content(id) ON DELETE CASCADE;


--
-- Name: filecloud_attachment filecloud_attachment_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_attachment
    ADD CONSTRAINT filecloud_attachment_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: filecloud_file_content filecloud_file_content_file_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_file_content
    ADD CONSTRAINT filecloud_file_content_file_id_fkey FOREIGN KEY (file_id) REFERENCES public.filecloud_file(id);


--
-- Name: filecloud_file_content filecloud_file_content_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_file_content
    ADD CONSTRAINT filecloud_file_content_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: filecloud_file filecloud_file_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_file
    ADD CONSTRAINT filecloud_file_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: filecloud_token filecloud_token_file_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_token
    ADD CONSTRAINT filecloud_token_file_id_fkey FOREIGN KEY (file_id) REFERENCES public.filecloud_file(id);


--
-- Name: filecloud_file last_content_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_file
    ADD CONSTRAINT last_content_id_fkey FOREIGN KEY (last_content_id) REFERENCES public.filecloud_file_content(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: filecloud_file owner_token_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.filecloud_file
    ADD CONSTRAINT owner_token_fkey FOREIGN KEY (owner_token) REFERENCES public.filecloud_token(token) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: sign_in sign_in_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.sign_in
    ADD CONSTRAINT sign_in_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: user_account_deletion user_account_deletion_auth_token_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_account_deletion
    ADD CONSTRAINT user_account_deletion_auth_token_id_fkey FOREIGN KEY (auth_token_id) REFERENCES public.auth_token(id);


--
-- Name: user_account_deletion user_account_deletion_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_account_deletion
    ADD CONSTRAINT user_account_deletion_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: user_email_change user_email_change_auth_token_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email_change
    ADD CONSTRAINT user_email_change_auth_token_id_fkey FOREIGN KEY (auth_token_id) REFERENCES public.auth_token(id);


--
-- Name: user_email_change user_email_change_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email_change
    ADD CONSTRAINT user_email_change_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: user_email_confirm user_email_confirm_auth_token_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email_confirm
    ADD CONSTRAINT user_email_confirm_auth_token_id_fkey FOREIGN KEY (auth_token_id) REFERENCES public.auth_token(id);


--
-- Name: user_email_confirm user_email_confirm_email_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email_confirm
    ADD CONSTRAINT user_email_confirm_email_id_fkey FOREIGN KEY (email_id) REFERENCES public.user_email(id);


--
-- Name: user_email user_email_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.user_email
    ADD CONSTRAINT user_email_user_id_fkey FOREIGN KEY (user_id) REFERENCES public."user"(id);


--
-- Name: website website_best_image_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.website
    ADD CONSTRAINT website_best_image_id_fkey FOREIGN KEY (best_image_id) REFERENCES public.website_image(id);


--
-- Name: website_image website_image_website_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: authpass
--

ALTER TABLE ONLY public.website_image
    ADD CONSTRAINT website_image_website_id_fkey FOREIGN KEY (website_id) REFERENCES public.website(id);


--
-- PostgreSQL database dump complete
--

\unrestrict FGgpPVC2shsXQ85YfZ9biA3rml7N8SBE7YVM0k5O1uxnKplAjitGIrqVIaSZlC2

