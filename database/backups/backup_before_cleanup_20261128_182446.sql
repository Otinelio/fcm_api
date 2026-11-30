--
-- PostgreSQL database dump
--

-- Dumped from database version 16.4 (Debian 16.4-1.pgdg110+2)
-- Dumped by pg_dump version 16.4 (Debian 16.4-1.pgdg110+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: tiger; Type: SCHEMA; Schema: -; Owner: loyalty_user
--

CREATE SCHEMA tiger;


ALTER SCHEMA tiger OWNER TO loyalty_user;

--
-- Name: tiger_data; Type: SCHEMA; Schema: -; Owner: loyalty_user
--

CREATE SCHEMA tiger_data;


ALTER SCHEMA tiger_data OWNER TO loyalty_user;

--
-- Name: topology; Type: SCHEMA; Schema: -; Owner: loyalty_user
--

CREATE SCHEMA topology;


ALTER SCHEMA topology OWNER TO loyalty_user;

--
-- Name: SCHEMA topology; Type: COMMENT; Schema: -; Owner: loyalty_user
--

COMMENT ON SCHEMA topology IS 'PostGIS Topology schema';


--
-- Name: fuzzystrmatch; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS fuzzystrmatch WITH SCHEMA public;


--
-- Name: EXTENSION fuzzystrmatch; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION fuzzystrmatch IS 'determine similarities and distance between strings';


--
-- Name: postgis; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;


--
-- Name: EXTENSION postgis; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis IS 'PostGIS geometry and geography spatial types and functions';


--
-- Name: postgis_tiger_geocoder; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis_tiger_geocoder WITH SCHEMA tiger;


--
-- Name: EXTENSION postgis_tiger_geocoder; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis_tiger_geocoder IS 'PostGIS tiger geocoder and reverse geocoder';


--
-- Name: postgis_topology; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis_topology WITH SCHEMA topology;


--
-- Name: EXTENSION postgis_topology; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis_topology IS 'PostGIS topology spatial types and functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: action_logs; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.action_logs (
    id bigint NOT NULL,
    restaurant_id bigint,
    staff_user_id bigint,
    action character varying(255) NOT NULL,
    target_type character varying(255),
    target_id character varying(255),
    meta json,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.action_logs OWNER TO loyalty_user;

--
-- Name: action_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.action_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.action_logs_id_seq OWNER TO loyalty_user;

--
-- Name: action_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.action_logs_id_seq OWNED BY public.action_logs.id;


--
-- Name: advertisements; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.advertisements (
    id bigint NOT NULL,
    title character varying(255) NOT NULL,
    subtitle character varying(255),
    description text,
    image_path character varying(255),
    link_url character varying(255),
    starts_at timestamp(0) without time zone,
    ends_at timestamp(0) without time zone,
    is_active boolean DEFAULT true NOT NULL,
    "order" integer DEFAULT 0 NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.advertisements OWNER TO loyalty_user;

--
-- Name: advertisements_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.advertisements_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.advertisements_id_seq OWNER TO loyalty_user;

--
-- Name: advertisements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.advertisements_id_seq OWNED BY public.advertisements.id;


--
-- Name: cache; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration bigint NOT NULL
);


ALTER TABLE public.cache OWNER TO loyalty_user;

--
-- Name: cache_locks; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration bigint NOT NULL
);


ALTER TABLE public.cache_locks OWNER TO loyalty_user;

--
-- Name: client_restaurant_geo_optins; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.client_restaurant_geo_optins (
    id bigint NOT NULL,
    client_id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    opted_in boolean DEFAULT false NOT NULL,
    radius_m integer DEFAULT 500 NOT NULL,
    last_notified_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    is_inside boolean DEFAULT false NOT NULL,
    last_entered_at timestamp(0) without time zone,
    last_exited_at timestamp(0) without time zone
);


ALTER TABLE public.client_restaurant_geo_optins OWNER TO loyalty_user;

--
-- Name: client_restaurant_geo_optins_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.client_restaurant_geo_optins_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.client_restaurant_geo_optins_id_seq OWNER TO loyalty_user;

--
-- Name: client_restaurant_geo_optins_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.client_restaurant_geo_optins_id_seq OWNED BY public.client_restaurant_geo_optins.id;


--
-- Name: clients; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.clients (
    id bigint NOT NULL,
    uuid uuid NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255),
    email character varying(255),
    phone character varying(255),
    password character varying(255),
    birthdate date,
    country character varying(255),
    city character varying(255),
    avatar_url character varying(255),
    fcm_token character varying(255),
    oauth_provider character varying(255),
    oauth_id character varying(255),
    phone_verified_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.clients OWNER TO loyalty_user;

--
-- Name: clients_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.clients_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.clients_id_seq OWNER TO loyalty_user;

--
-- Name: clients_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.clients_id_seq OWNED BY public.clients.id;


--
-- Name: device_tokens; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.device_tokens (
    id bigint NOT NULL,
    token character varying(500) NOT NULL,
    platform character varying(255),
    last_used_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    tokenable_type character varying(255),
    tokenable_id bigint,
    CONSTRAINT device_tokens_platform_check CHECK (((platform IS NULL) OR ((platform)::text = ANY ((ARRAY['android'::character varying, 'ios'::character varying, 'web'::character varying])::text[]))))
);


ALTER TABLE public.device_tokens OWNER TO loyalty_user;

--
-- Name: device_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.device_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.device_tokens_id_seq OWNER TO loyalty_user;

--
-- Name: device_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.device_tokens_id_seq OWNED BY public.device_tokens.id;


--
-- Name: failed_jobs; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection character varying(255) NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.failed_jobs OWNER TO loyalty_user;

--
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.failed_jobs_id_seq OWNER TO loyalty_user;

--
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.failed_jobs_id_seq OWNED BY public.failed_jobs.id;


--
-- Name: job_batches; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer
);


ALTER TABLE public.job_batches OWNER TO loyalty_user;

--
-- Name: jobs; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);


ALTER TABLE public.jobs OWNER TO loyalty_user;

--
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.jobs_id_seq OWNER TO loyalty_user;

--
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.jobs_id_seq OWNED BY public.jobs.id;


--
-- Name: loyalty_cards; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.loyalty_cards (
    id bigint NOT NULL,
    client_id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    loyalty_program_id bigint NOT NULL,
    card_code character varying(255) NOT NULL,
    qr_token character varying(255),
    progress json,
    cashback_balance_fcfa numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    vip_tier character varying(255),
    status character varying(255) DEFAULT 'active'::character varying NOT NULL,
    last_activity_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    completed_at timestamp(0) without time zone,
    max_level_name character varying(255),
    max_level_order integer,
    max_level_reached_at timestamp(0) without time zone,
    cycles_completed integer DEFAULT 0 NOT NULL,
    referral_code character varying(255),
    referral_qr_token character varying(255)
);


ALTER TABLE public.loyalty_cards OWNER TO loyalty_user;

--
-- Name: loyalty_cards_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.loyalty_cards_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.loyalty_cards_id_seq OWNER TO loyalty_user;

--
-- Name: loyalty_cards_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.loyalty_cards_id_seq OWNED BY public.loyalty_cards.id;


--
-- Name: loyalty_program_tiers; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.loyalty_program_tiers (
    id bigint NOT NULL,
    loyalty_program_id bigint NOT NULL,
    "order" smallint NOT NULL,
    goal integer NOT NULL,
    level_name character varying(255),
    reward_description character varying(255),
    validity_days integer,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    reveal_reward boolean DEFAULT true NOT NULL,
    icon_key character varying(255)
);


ALTER TABLE public.loyalty_program_tiers OWNER TO loyalty_user;

--
-- Name: loyalty_program_tiers_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.loyalty_program_tiers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.loyalty_program_tiers_id_seq OWNER TO loyalty_user;

--
-- Name: loyalty_program_tiers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.loyalty_program_tiers_id_seq OWNED BY public.loyalty_program_tiers.id;


--
-- Name: loyalty_programs; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.loyalty_programs (
    id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    name character varying(255) NOT NULL,
    type character varying(255) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    config json,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    loops boolean DEFAULT true NOT NULL
);


ALTER TABLE public.loyalty_programs OWNER TO loyalty_user;

--
-- Name: loyalty_programs_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.loyalty_programs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.loyalty_programs_id_seq OWNER TO loyalty_user;

--
-- Name: loyalty_programs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.loyalty_programs_id_seq OWNED BY public.loyalty_programs.id;


--
-- Name: loyalty_rewards; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.loyalty_rewards (
    id bigint NOT NULL,
    loyalty_card_id bigint,
    restaurant_id bigint NOT NULL,
    title character varying(255) NOT NULL,
    status character varying(255) DEFAULT 'available'::character varying NOT NULL,
    redeem_token character varying(255) NOT NULL,
    unlocked_at timestamp(0) without time zone NOT NULL,
    expires_at timestamp(0) without time zone,
    used_at timestamp(0) without time zone,
    used_by_staff_user_id bigint,
    canceled_at timestamp(0) without time zone,
    canceled_by_staff_user_id bigint,
    cancel_reason character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    program_tier_id bigint,
    loyalty_transaction_id bigint,
    source character varying(255) DEFAULT 'tier'::character varying NOT NULL,
    is_surprise boolean DEFAULT false NOT NULL
);


ALTER TABLE public.loyalty_rewards OWNER TO loyalty_user;

--
-- Name: loyalty_rewards_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.loyalty_rewards_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.loyalty_rewards_id_seq OWNER TO loyalty_user;

--
-- Name: loyalty_rewards_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.loyalty_rewards_id_seq OWNED BY public.loyalty_rewards.id;


--
-- Name: loyalty_transactions; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.loyalty_transactions (
    id bigint NOT NULL,
    loyalty_card_id bigint,
    staff_user_id bigint,
    type character varying(255) NOT NULL,
    value numeric(12,2) NOT NULL,
    montant_commande_fcfa numeric(12,2),
    validation_method character varying(255),
    status character varying(255) DEFAULT 'valid'::character varying NOT NULL,
    canceled_by_staff_user_id bigint,
    canceled_at timestamp(0) without time zone,
    meta json,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    is_suspicious boolean DEFAULT false NOT NULL,
    suspicious_reason character varying(255)
);


ALTER TABLE public.loyalty_transactions OWNER TO loyalty_user;

--
-- Name: loyalty_transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.loyalty_transactions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.loyalty_transactions_id_seq OWNER TO loyalty_user;

--
-- Name: loyalty_transactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.loyalty_transactions_id_seq OWNED BY public.loyalty_transactions.id;


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


ALTER TABLE public.migrations OWNER TO loyalty_user;

--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.migrations_id_seq OWNER TO loyalty_user;

--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: model_has_permissions; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.model_has_permissions (
    permission_id bigint NOT NULL,
    model_type character varying(255) NOT NULL,
    model_id bigint NOT NULL
);


ALTER TABLE public.model_has_permissions OWNER TO loyalty_user;

--
-- Name: model_has_roles; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.model_has_roles (
    role_id bigint NOT NULL,
    model_type character varying(255) NOT NULL,
    model_id bigint NOT NULL
);


ALTER TABLE public.model_has_roles OWNER TO loyalty_user;

--
-- Name: notification_campaigns; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.notification_campaigns (
    id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    title character varying(255),
    message text,
    kind character varying(255) DEFAULT 'manual'::character varying NOT NULL,
    trigger_type character varying(255),
    target json,
    scheduled_at timestamp(0) without time zone,
    sent_at timestamp(0) without time zone,
    status character varying(255) DEFAULT 'draft'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    archived_at timestamp(0) without time zone,
    image_url character varying(255),
    type character varying(255) DEFAULT 'promotion'::character varying NOT NULL
);


ALTER TABLE public.notification_campaigns OWNER TO loyalty_user;

--
-- Name: notification_campaigns_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.notification_campaigns_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notification_campaigns_id_seq OWNER TO loyalty_user;

--
-- Name: notification_campaigns_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.notification_campaigns_id_seq OWNED BY public.notification_campaigns.id;


--
-- Name: notification_logs; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.notification_logs (
    id bigint NOT NULL,
    notification_campaign_id bigint,
    client_id bigint NOT NULL,
    restaurant_id bigint,
    channel character varying(255) DEFAULT 'fcm'::character varying NOT NULL,
    status character varying(255) DEFAULT 'sent'::character varying NOT NULL,
    failure_reason text,
    sent_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.notification_logs OWNER TO loyalty_user;

--
-- Name: notification_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.notification_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notification_logs_id_seq OWNER TO loyalty_user;

--
-- Name: notification_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.notification_logs_id_seq OWNED BY public.notification_logs.id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.notifications (
    id bigint NOT NULL,
    notifiable_type character varying(255) NOT NULL,
    notifiable_id bigint NOT NULL,
    type character varying(255) NOT NULL,
    title character varying(255) NOT NULL,
    body text NOT NULL,
    data json,
    read_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.notifications OWNER TO loyalty_user;

--
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notifications_id_seq OWNER TO loyalty_user;

--
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);


ALTER TABLE public.password_reset_tokens OWNER TO loyalty_user;

--
-- Name: payment_transactions; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.payment_transactions (
    id bigint NOT NULL,
    restaurant_subscription_id bigint NOT NULL,
    fedapay_transaction_id character varying(255),
    fedapay_reference character varying(255),
    amount_xof integer NOT NULL,
    mode character varying(255),
    status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    raw_payload json,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.payment_transactions OWNER TO loyalty_user;

--
-- Name: payment_transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.payment_transactions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.payment_transactions_id_seq OWNER TO loyalty_user;

--
-- Name: payment_transactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.payment_transactions_id_seq OWNED BY public.payment_transactions.id;


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.permissions (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    guard_name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.permissions OWNER TO loyalty_user;

--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.permissions_id_seq OWNER TO loyalty_user;

--
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- Name: personal_access_tokens; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.personal_access_tokens (
    id bigint NOT NULL,
    tokenable_type character varying(255) NOT NULL,
    tokenable_id bigint NOT NULL,
    name text NOT NULL,
    token character varying(64) NOT NULL,
    abilities text,
    last_used_at timestamp(0) without time zone,
    expires_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.personal_access_tokens OWNER TO loyalty_user;

--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.personal_access_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.personal_access_tokens_id_seq OWNER TO loyalty_user;

--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.personal_access_tokens_id_seq OWNED BY public.personal_access_tokens.id;


--
-- Name: plans; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.plans (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    price_monthly numeric(10,2) DEFAULT '0'::numeric NOT NULL,
    price_yearly numeric(10,2) DEFAULT '0'::numeric NOT NULL,
    max_staff integer DEFAULT 1 NOT NULL,
    max_loyalty_programs integer DEFAULT 1 NOT NULL,
    max_clients integer,
    allows_cashback boolean DEFAULT false NOT NULL,
    allows_vip boolean DEFAULT false NOT NULL,
    allows_auto_notifications boolean DEFAULT false NOT NULL,
    allows_geolocation boolean DEFAULT false NOT NULL,
    allows_marketplace boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.plans OWNER TO loyalty_user;

--
-- Name: plans_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.plans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.plans_id_seq OWNER TO loyalty_user;

--
-- Name: plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.plans_id_seq OWNED BY public.plans.id;


--
-- Name: referrals; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.referrals (
    id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    referrer_client_id bigint NOT NULL,
    referrer_card_id bigint NOT NULL,
    referred_client_id bigint NOT NULL,
    referred_card_id bigint NOT NULL,
    status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    validated_at timestamp(0) without time zone,
    reward_loyalty_reward_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    referred_reward_loyalty_reward_id bigint
);


ALTER TABLE public.referrals OWNER TO loyalty_user;

--
-- Name: referrals_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.referrals_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.referrals_id_seq OWNER TO loyalty_user;

--
-- Name: referrals_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.referrals_id_seq OWNED BY public.referrals.id;


--
-- Name: restaurant_affinities; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.restaurant_affinities (
    id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    related_restaurant_id bigint NOT NULL,
    score numeric(8,4) DEFAULT '0'::numeric NOT NULL,
    computed_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.restaurant_affinities OWNER TO loyalty_user;

--
-- Name: restaurant_affinities_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.restaurant_affinities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.restaurant_affinities_id_seq OWNER TO loyalty_user;

--
-- Name: restaurant_affinities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.restaurant_affinities_id_seq OWNED BY public.restaurant_affinities.id;


--
-- Name: restaurants; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.restaurants (
    id bigint NOT NULL,
    uuid uuid NOT NULL,
    name character varying(255),
    email character varying(255) NOT NULL,
    phone character varying(255),
    password character varying(255),
    plan_id bigint,
    logo_url character varying(255),
    address text,
    city character varying(255),
    location public.geometry(Point),
    qr_token character varying(255),
    status character varying(255) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    category character varying(255),
    description text,
    whatsapp character varying(255),
    instagram character varying(255),
    facebook character varying(255),
    tiktok character varying(255),
    oauth_provider character varying(255),
    oauth_id character varying(255),
    sms_credits integer DEFAULT 100 NOT NULL,
    country character varying(255),
    short_code character varying(8),
    notification_preferences json,
    opening_hours json,
    deleted_at timestamp(0) without time zone,
    proximity_settings json,
    social_profiles json,
    fcm_suspended boolean DEFAULT false NOT NULL,
    fcm_suspended_at timestamp(0) without time zone,
    fcm_suspension_reason text
);


ALTER TABLE public.restaurants OWNER TO loyalty_user;

--
-- Name: restaurants_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.restaurants_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.restaurants_id_seq OWNER TO loyalty_user;

--
-- Name: restaurants_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.restaurants_id_seq OWNED BY public.restaurants.id;


--
-- Name: reviews; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.reviews (
    id bigint NOT NULL,
    client_id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    rating integer NOT NULL,
    comment text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.reviews OWNER TO loyalty_user;

--
-- Name: reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.reviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.reviews_id_seq OWNER TO loyalty_user;

--
-- Name: reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.reviews_id_seq OWNED BY public.reviews.id;


--
-- Name: reward_notification_logs; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.reward_notification_logs (
    id bigint NOT NULL,
    reward_id bigint NOT NULL,
    channel character varying(255) NOT NULL,
    status character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.reward_notification_logs OWNER TO loyalty_user;

--
-- Name: reward_notification_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.reward_notification_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.reward_notification_logs_id_seq OWNER TO loyalty_user;

--
-- Name: reward_notification_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.reward_notification_logs_id_seq OWNED BY public.reward_notification_logs.id;


--
-- Name: rewards; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.rewards (
    id bigint NOT NULL,
    customer_id bigint NOT NULL,
    title character varying(255) NOT NULL,
    description text,
    unlocked_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.rewards OWNER TO loyalty_user;

--
-- Name: rewards_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.rewards_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.rewards_id_seq OWNER TO loyalty_user;

--
-- Name: rewards_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.rewards_id_seq OWNED BY public.rewards.id;


--
-- Name: role_has_permissions; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.role_has_permissions (
    permission_id bigint NOT NULL,
    role_id bigint NOT NULL
);


ALTER TABLE public.role_has_permissions OWNER TO loyalty_user;

--
-- Name: roles; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    guard_name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.roles OWNER TO loyalty_user;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO loyalty_user;

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.sessions (
    id character varying(255) NOT NULL,
    user_id bigint,
    ip_address character varying(45),
    user_agent text,
    payload text NOT NULL,
    last_activity integer NOT NULL
);


ALTER TABLE public.sessions OWNER TO loyalty_user;

--
-- Name: staff_users; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.staff_users (
    id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    phone character varying(255),
    password character varying(255) NOT NULL,
    role character varying(255) DEFAULT 'operator'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT staff_users_role_check CHECK (((role)::text = ANY ((ARRAY['admin'::character varying, 'operator'::character varying])::text[])))
);


ALTER TABLE public.staff_users OWNER TO loyalty_user;

--
-- Name: staff_users_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.staff_users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.staff_users_id_seq OWNER TO loyalty_user;

--
-- Name: staff_users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.staff_users_id_seq OWNED BY public.staff_users.id;


--
-- Name: subscriptions; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.subscriptions (
    id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    plan_id bigint,
    status character varying(255) DEFAULT 'active'::character varying NOT NULL,
    billing_cycle character varying(255) DEFAULT 'monthly'::character varying NOT NULL,
    starts_at timestamp(0) without time zone,
    ends_at timestamp(0) without time zone,
    canceled_at timestamp(0) without time zone,
    payment_reference character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.subscriptions OWNER TO loyalty_user;

--
-- Name: subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.subscriptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.subscriptions_id_seq OWNER TO loyalty_user;

--
-- Name: subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.subscriptions_id_seq OWNED BY public.subscriptions.id;


--
-- Name: super_admins; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.super_admins (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    role character varying(255) DEFAULT 'admin'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.super_admins OWNER TO loyalty_user;

--
-- Name: super_admins_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.super_admins_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.super_admins_id_seq OWNER TO loyalty_user;

--
-- Name: super_admins_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.super_admins_id_seq OWNED BY public.super_admins.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: loyalty_user
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    email_verified_at timestamp(0) without time zone,
    password character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    birthday date,
    loyalty_points integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.users OWNER TO loyalty_user;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: loyalty_user
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO loyalty_user;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: loyalty_user
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: action_logs id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.action_logs ALTER COLUMN id SET DEFAULT nextval('public.action_logs_id_seq'::regclass);


--
-- Name: advertisements id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.advertisements ALTER COLUMN id SET DEFAULT nextval('public.advertisements_id_seq'::regclass);


--
-- Name: client_restaurant_geo_optins id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.client_restaurant_geo_optins ALTER COLUMN id SET DEFAULT nextval('public.client_restaurant_geo_optins_id_seq'::regclass);


--
-- Name: clients id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.clients ALTER COLUMN id SET DEFAULT nextval('public.clients_id_seq'::regclass);


--
-- Name: device_tokens id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.device_tokens ALTER COLUMN id SET DEFAULT nextval('public.device_tokens_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- Name: jobs id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.jobs ALTER COLUMN id SET DEFAULT nextval('public.jobs_id_seq'::regclass);


--
-- Name: loyalty_cards id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards ALTER COLUMN id SET DEFAULT nextval('public.loyalty_cards_id_seq'::regclass);


--
-- Name: loyalty_program_tiers id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_program_tiers ALTER COLUMN id SET DEFAULT nextval('public.loyalty_program_tiers_id_seq'::regclass);


--
-- Name: loyalty_programs id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_programs ALTER COLUMN id SET DEFAULT nextval('public.loyalty_programs_id_seq'::regclass);


--
-- Name: loyalty_rewards id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards ALTER COLUMN id SET DEFAULT nextval('public.loyalty_rewards_id_seq'::regclass);


--
-- Name: loyalty_transactions id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_transactions ALTER COLUMN id SET DEFAULT nextval('public.loyalty_transactions_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: notification_campaigns id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notification_campaigns ALTER COLUMN id SET DEFAULT nextval('public.notification_campaigns_id_seq'::regclass);


--
-- Name: notification_logs id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notification_logs ALTER COLUMN id SET DEFAULT nextval('public.notification_logs_id_seq'::regclass);


--
-- Name: notifications id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);


--
-- Name: payment_transactions id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.payment_transactions ALTER COLUMN id SET DEFAULT nextval('public.payment_transactions_id_seq'::regclass);


--
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- Name: personal_access_tokens id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('public.personal_access_tokens_id_seq'::regclass);


--
-- Name: plans id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.plans ALTER COLUMN id SET DEFAULT nextval('public.plans_id_seq'::regclass);


--
-- Name: referrals id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals ALTER COLUMN id SET DEFAULT nextval('public.referrals_id_seq'::regclass);


--
-- Name: restaurant_affinities id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurant_affinities ALTER COLUMN id SET DEFAULT nextval('public.restaurant_affinities_id_seq'::regclass);


--
-- Name: restaurants id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurants ALTER COLUMN id SET DEFAULT nextval('public.restaurants_id_seq'::regclass);


--
-- Name: reviews id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.reviews ALTER COLUMN id SET DEFAULT nextval('public.reviews_id_seq'::regclass);


--
-- Name: reward_notification_logs id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.reward_notification_logs ALTER COLUMN id SET DEFAULT nextval('public.reward_notification_logs_id_seq'::regclass);


--
-- Name: rewards id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.rewards ALTER COLUMN id SET DEFAULT nextval('public.rewards_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: staff_users id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.staff_users ALTER COLUMN id SET DEFAULT nextval('public.staff_users_id_seq'::regclass);


--
-- Name: subscriptions id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.subscriptions ALTER COLUMN id SET DEFAULT nextval('public.subscriptions_id_seq'::regclass);


--
-- Name: super_admins id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.super_admins ALTER COLUMN id SET DEFAULT nextval('public.super_admins_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: action_logs; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.action_logs (id, restaurant_id, staff_user_id, action, target_type, target_id, meta, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: advertisements; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.advertisements (id, title, subtitle, description, image_path, link_url, starts_at, ends_at, is_active, "order", created_at, updated_at) FROM stdin;
1	Offre 1	NOUVEAU	\N	advertisements/01M3M97J3R3AB71DMDZ6WKG3J1.png	\N	\N	\N	t	0	2026-09-28 15:13:14	2026-09-28 15:13:14
2	Offre 2	-20%	\N	advertisements/01M3M996AWQGSXVKA2M6W6XY8M.jpeg	\N	\N	\N	t	0	2026-09-28 15:14:07	2026-09-28 15:14:07
\.


--
-- Data for Name: cache; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.cache (key, value, expiration) FROM stdin;
laravel-cache-livewire-rate-limiter:c8357ae76ffbd33d0588737e09905d9d3bb698dc:timer	i:1791312994;	1791312994
laravel-cache-livewire-rate-limiter:c8357ae76ffbd33d0588737e09905d9d3bb698dc	i:1;	1791312994
laravel-cache-353911ea95bb764eacba030faa717a32639df1ce:timer	i:1795728872;	1795728872
laravel-cache-f07249bd8ff69f3fad1ad182cc1865e1:timer	i:1795697693;	1795697693
laravel-cache-a0ded743da644a8b7d12bb9a50a32110:timer	i:1795692791;	1795692791
laravel-cache-otidumeando+3@gmail.com|127.0.0.1	i:2;	1792739010
laravel-cache-login:restaurant:otidumeando+1@gmail.com:timer	i:1792738999;	1792738999
laravel-cache-login:restaurant:otidumeando+1@gmail.com	i:1;	1792738999
laravel-cache-otidumeando+1@gmail.com|127.0.0.1:timer	i:1792738999;	1792738999
laravel-cache-a0ded743da644a8b7d12bb9a50a32110	i:2;	1795692791
laravel-cache-fb644351560d8296fe6da332236b1f8d61b2828a:timer	i:1795718896;	1795718896
laravel-cache-login:client:+22898989898:timer	i:1794567272;	1794567272
laravel-cache-a48fa06963cec8ee775e1fb9f31c853e4734d1ca	i:2;	1795718762
laravel-cache-353911ea95bb764eacba030faa717a32639df1ce	i:1;	1795728872
laravel-cache-8e7c22a0b6d22ae03b94c2f41945cfc4db0449bb:timer	i:1795828998;	1795828998
laravel-cache-f07249bd8ff69f3fad1ad182cc1865e1	i:3;	1795697693
laravel-cache-e9785dbd1f517ad9d241897571e110da75d115d5:timer	i:1795714440;	1795714440
laravel-cache-1574bddb75c78a6fd2251d61e2993b5146201319:timer	i:1791317666;	1791317666
laravel-cache-0716d9708d321ffb6a00818614779e779925365c:timer	i:1791403745;	1791403745
laravel-cache-8e7c22a0b6d22ae03b94c2f41945cfc4db0449bb	i:1;	1795828998
laravel-cache-cb4e5208b4cd87268b208e49452ed6e89a68e0b8	i:1;	1795765831
laravel-cache-login:client:+22898989898	i:1;	1794567272
laravel-cache-1574bddb75c78a6fd2251d61e2993b5146201319	i:1;	1791317666
laravel-cache-98fbc42faedc02492397cb5962ea3a3ffc0a9243:timer	i:1795711400;	1795711400
laravel-cache-+22898989898|127.0.0.1:timer	i:1794567272;	1794567272
laravel-cache-otidumeando+1@gmail.com|127.0.0.1	i:2;	1792738999
laravel-cache-+22898989898|127.0.0.1	i:1;	1794567272
laravel-cache-login:restaurant:otidumeando+2@gmail.com:timer	i:1792739006;	1792739006
laravel-cache-0716d9708d321ffb6a00818614779e779925365c	i:2;	1791403745
laravel-cache-login:restaurant:otidumeando+2@gmail.com	i:1;	1792739006
laravel-cache-login:restaurant:otidumeando7@gmail.com:timer	i:1791310219;	1791310219
laravel-cache-login:restaurant:otidumeando7@gmail.com	i:1;	1791310219
laravel-cache-otidumeando7@gmail.com|127.0.0.1:timer	i:1791310219;	1791310219
laravel-cache-otidumeando+2@gmail.com|127.0.0.1:timer	i:1792739006;	1792739006
laravel-cache-98fbc42faedc02492397cb5962ea3a3ffc0a9243	i:1;	1795711400
laravel-cache-otidumeando7@gmail.com|127.0.0.1	i:2;	1791310219
laravel-cache-e9785dbd1f517ad9d241897571e110da75d115d5	i:3;	1795714440
laravel-cache-otidumeando+2@gmail.com|127.0.0.1	i:2;	1792739006
laravel-cache-f1abd670358e036c31296e66b3b66c382ac00812:timer	i:1795736152;	1795736152
laravel-cache-login:restaurant:otidumeando+3@gmail.com:timer	i:1792739010;	1792739010
laravel-cache-f1abd670358e036c31296e66b3b66c382ac00812	i:1;	1795736152
laravel-cache-login:restaurant:otidumeando+3@gmail.com	i:1;	1792739010
laravel-cache-otidumeando+3@gmail.com|127.0.0.1:timer	i:1792739010;	1792739010
laravel-cache-67aaaf67666f55549f07e7eb85321085bc421656	i:1;	1795737318
laravel-cache-67aaaf67666f55549f07e7eb85321085bc421656:timer	i:1795737318;	1795737318
laravel-cache-399b5fe7897246573a60677b71f05a170acf14d4:timer	i:1795737455;	1795737455
laravel-cache-a48fa06963cec8ee775e1fb9f31c853e4734d1ca:timer	i:1795718762;	1795718762
laravel-cache-login:client:+22890000000:timer	i:1795649002;	1795649002
laravel-cache-login:client:+22890000000	i:1;	1795649002
laravel-cache-+22890000000|127.0.0.1:timer	i:1795649002;	1795649002
laravel-cache-+22890000000|127.0.0.1	i:1;	1795649002
laravel-cache-login:ip:127.0.0.1:timer	i:1795649002;	1795649002
laravel-cache-fb644351560d8296fe6da332236b1f8d61b2828a	i:1;	1795718896
laravel-cache-399b5fe7897246573a60677b71f05a170acf14d4	i:3;	1795737455
laravel-cache-cb4e5208b4cd87268b208e49452ed6e89a68e0b8:timer	i:1795765831;	1795765831
laravel-cache-f166eac504c82472ef2d7470af47e52f40fa7fbf:timer	i:1795826488;	1795826488
laravel-cache-e2d02a932a84510479923a28c3b4e98c:timer	i:1795708700;	1795708700
laravel-cache-e2d02a932a84510479923a28c3b4e98c	i:1;	1795708700
laravel-cache-6029bb3862076cd812a0c366616c5be0e3783a22:timer	i:1795767149;	1795767149
laravel-cache-6029bb3862076cd812a0c366616c5be0e3783a22	i:1;	1795767149
laravel-cache-1b6453892473a467d07372d45eb05abc2031647a:timer	i:1795767393;	1795767393
laravel-cache-f166eac504c82472ef2d7470af47e52f40fa7fbf	i:1;	1795826488
laravel-cache-1b6453892473a467d07372d45eb05abc2031647a	i:2;	1795767393
laravel-cache-9bfa80688ce5791b22c2cba15d9dc425:timer	i:1795722801;	1795722801
laravel-cache-9bfa80688ce5791b22c2cba15d9dc425	i:3;	1795722801
laravel-cache-93c786c730b812af4f91f7c3df06d8e586d0b7b0:timer	i:1795776604;	1795776604
laravel-cache-fa689c57d91fcd57df9b5a872d2f6a65afd0059f:timer	i:1795734548;	1795734548
laravel-cache-fab0ddaee2f18f2d2d1ec9e737c22437:timer	i:1795733924;	1795733924
laravel-cache-fab0ddaee2f18f2d2d1ec9e737c22437	i:1;	1795733924
laravel-cache-fa689c57d91fcd57df9b5a872d2f6a65afd0059f	i:1;	1795734548
laravel-cache-d366f30768d3248ca110ede238d3b84880423ba0:timer	i:1795774990;	1795774990
laravel-cache-d366f30768d3248ca110ede238d3b84880423ba0	i:1;	1795774990
laravel-cache-93c786c730b812af4f91f7c3df06d8e586d0b7b0	i:1;	1795776604
laravel-cache-login:staff:otidumeando+1@gmail.com:timer	i:1792739000;	1792739000
laravel-cache-login:staff:otidumeando+1@gmail.com	i:1;	1792739000
laravel-cache-login:staff:otidumeando+2@gmail.com:timer	i:1792739007;	1792739007
laravel-cache-64ce54982f813a8fe2f28f3c7a0d1263:timer	i:1790876712;	1790876712
laravel-cache-login:client:+22897472701:timer	i:1790807224;	1790807224
laravel-cache-login:client:+22897472701	i:1;	1790807224
laravel-cache-+22897472701|127.0.0.1:timer	i:1790807224;	1790807224
laravel-cache-+22897472701|127.0.0.1	i:1;	1790807224
laravel-cache-64ce54982f813a8fe2f28f3c7a0d1263	i:1;	1790876712
laravel-cache-login:staff:otidumeando+2@gmail.com	i:1;	1792739007
laravel-cache-login:staff:otidumeando+3@gmail.com:timer	i:1792739011;	1792739011
laravel-cache-3564d0d25991e206e572b23113e2311110e5a7a7:timer	i:1795868341;	1795868341
laravel-cache-17756d43fdc265ced6d30e683a92b773fc8a23df:timer	i:1795722838;	1795722838
laravel-cache-2b51a8ce92dd443d5c9e958cf82ee7a7d0fbc711	i:1;	1795732770
laravel-cache-login:staff:otidumeando7@gmail.com:timer	i:1791310220;	1791310220
laravel-cache-login:staff:otidumeando7@gmail.com	i:1;	1791310220
laravel-cache-cb7a1d775e800fd1ee4049f7dca9e041eb9ba083:timer	i:1790869327;	1790869327
laravel-cache-cb7a1d775e800fd1ee4049f7dca9e041eb9ba083	i:1;	1790869327
laravel-cache-5b384ce32d8cdef02bc3a139d4cac0a22bb029e8:timer	i:1795736130;	1795736130
laravel-cache-login:staff:otidumeando+3@gmail.com	i:1;	1792739011
laravel-cache-5c785c036466adea360111aa28563bfd556b5fba:timer	i:1795711444;	1795711444
laravel-cache-b9310ce92e37062b7de5f597a19d3d612a847578:timer	i:1795868445;	1795868445
laravel-cache-5c785c036466adea360111aa28563bfd556b5fba	i:1;	1795711444
laravel-cache-c434a5a7819dc1422154be9bd347436fb532904f:timer	i:1795713267;	1795713267
laravel-cache-c434a5a7819dc1422154be9bd347436fb532904f	i:1;	1795713267
laravel-cache-5b384ce32d8cdef02bc3a139d4cac0a22bb029e8	i:1;	1795736130
laravel-cache-17756d43fdc265ced6d30e683a92b773fc8a23df	i:1;	1795722838
laravel-cache-login:client:+22892909090:timer	i:1794576792;	1794576792
laravel-cache-e1822db470e60d090affd0956d743cb0e7cdf113	i:1;	1795889852
laravel-cache-login:ip:2c0f:f0f8:65a:d500:a76f:c1cf:7054:d978	i:2;	1795868341
laravel-cache-+22892909090|127.0.0.1:timer	i:1794576792;	1794576792
laravel-cache-login:ip:2c0f:f0f8:65a:d500:a76f:c1cf:7054:d978:timer	i:1795868341;	1795868341
laravel-cache-3564d0d25991e206e572b23113e2311110e5a7a7	i:3;	1795868341
laravel-cache-2b51a8ce92dd443d5c9e958cf82ee7a7d0fbc711:timer	i:1795732770;	1795732770
laravel-cache-902ba3cda1883801594b6e1b452790cc53948fda	i:2;	1795782413
laravel-cache-b0a7a37ee8e065203ba8c99f0fd2da0c:timer	i:1795718830;	1795718830
laravel-cache-b6692ea5df920cad691c20319a6fffd7a4a766b8:timer	i:1795782015;	1795782015
laravel-cache-b0a7a37ee8e065203ba8c99f0fd2da0c	i:1;	1795718830
laravel-cache-b9310ce92e37062b7de5f597a19d3d612a847578	i:1;	1795868445
laravel-cache-login:client:+22892909090	i:3;	1794576792
laravel-cache-+22892909090|127.0.0.1	i:3;	1794576792
laravel-cache-illuminate:queue:restart	i:1795771612;	2111131612
laravel-cache-b6692ea5df920cad691c20319a6fffd7a4a766b8	i:3;	1795782015
laravel-cache-2a8b97ff4274ad48fa6a56bcf73e49e7a62d0d01:timer	i:1795765960;	1795765960
laravel-cache-login:ip:2c0f:f0f8:65a:d500:355b:26af:3647:a52c:timer	i:1795728159;	1795728159
laravel-cache-22d200f8670dbdb3e253a90eee5098477c95c23d:timer	i:1795691982;	1795691982
laravel-cache-22d200f8670dbdb3e253a90eee5098477c95c23d	i:1;	1795691982
laravel-cache-2a8b97ff4274ad48fa6a56bcf73e49e7a62d0d01	i:1;	1795765960
laravel-cache-7b12dbf86ebadf94c65e8a8858142fee2e8c4bcb:timer	i:1795766884;	1795766884
laravel-cache-8f9ff995c31de503e95780aa6b9b88f618df5bc2:timer	i:1795773080;	1795773080
laravel-cache-7b12dbf86ebadf94c65e8a8858142fee2e8c4bcb	i:2;	1795766884
laravel-cache-902ba3cda1883801594b6e1b452790cc53948fda:timer	i:1795782413;	1795782413
laravel-cache-7719a1c782a1ba91c031a682a0a2f8658209adbf	i:2;	1795821350
laravel-cache-5ed9895d76d217877a78440631cb65fe60374ed2:timer	i:1795782955;	1795782955
laravel-cache-5ed9895d76d217877a78440631cb65fe60374ed2	i:1;	1795782955
laravel-cache-8f9ff995c31de503e95780aa6b9b88f618df5bc2	i:1;	1795773080
laravel-cache-e1822db470e60d090affd0956d743cb0e7cdf113:timer	i:1795889852;	1795889852
laravel-cache-7719a1c782a1ba91c031a682a0a2f8658209adbf:timer	i:1795821350;	1795821350
laravel-cache-b7eb6c689c037217079766fdb77c3bac3e51cb4c:timer	i:1795868261;	1795868261
laravel-cache-b7eb6c689c037217079766fdb77c3bac3e51cb4c	i:1;	1795868261
laravel-cache-356a192b7913b04c54574d18c28d46e6395428ab:timer	i:1795868436;	1795868436
laravel-cache-356a192b7913b04c54574d18c28d46e6395428ab	i:2;	1795868436
laravel-cache-632667547e7cd3e0466547863e1207a8c0c0c549:timer	i:1795824848;	1795824848
laravel-cache-fb55e25b0703598c96830caabfd6dc8d50088478:timer	i:1795819355;	1795819355
laravel-cache-632667547e7cd3e0466547863e1207a8c0c0c549	i:1;	1795824848
laravel-cache-63a79b36fd71ac7d48ed2b4d575c147297e440d0:timer	i:1795782008;	1795782008
laravel-cache-63a79b36fd71ac7d48ed2b4d575c147297e440d0	i:1;	1795782008
laravel-cache-0a57cb53ba59c46fc4b692527a38a87c78d84028:timer	i:1795884089;	1795884089
laravel-cache-fb55e25b0703598c96830caabfd6dc8d50088478	i:1;	1795819355
laravel-cache-408e1f2bdf6a06075012eb05999904d16854c338:timer	i:1795782391;	1795782391
laravel-cache-408e1f2bdf6a06075012eb05999904d16854c338	i:1;	1795782391
laravel-cache-0a57cb53ba59c46fc4b692527a38a87c78d84028	i:1;	1795884089
laravel-cache-972a67c48192728a34979d9a35164c1295401b71:timer	i:1795889505;	1795889505
laravel-cache-c1dfd96eea8cc2b62785275bca38ac261256e278:timer	i:1795782966;	1795782966
laravel-cache-c1dfd96eea8cc2b62785275bca38ac261256e278	i:1;	1795782966
laravel-cache-84bd7626633d905754c6ce7ad558a848e50ebee1:timer	i:1795821560;	1795821560
laravel-cache-64e095fe763fc62418378753f9402623bea9e227:timer	i:1795789089;	1795789089
laravel-cache-64e095fe763fc62418378753f9402623bea9e227	i:1;	1795789089
laravel-cache-84bd7626633d905754c6ce7ad558a848e50ebee1	i:1;	1795821560
laravel-cache-7ddeba7def64e451989aa910cf58dee7:timer	i:1795866231;	1795866231
laravel-cache-972a67c48192728a34979d9a35164c1295401b71	i:1;	1795889505
laravel-cache-be9d4eafc46bdcc03f25094ac9d91e48c395b950:timer	i:1795827671;	1795827671
laravel-cache-2e01e17467891f7c933dbaa00e1459d23db3fe4f:timer	i:1795823201;	1795823201
laravel-cache-2e01e17467891f7c933dbaa00e1459d23db3fe4f	i:1;	1795823201
laravel-cache-fcm_access_token	s:1024:"ya29.c.c0AZ4bNpYtAP5eBaYUiKnjQepzRtpU9VyAMzEvnO9ykaP3qLhp8tLVnF49m_-hqSwVnYhHgbQRyPFgtGxznQmPSp40kiDDLHpSCJ5pbg-fyurrpwLXr5MDsSmKqtAltQTprLMqoaG9FKfZwZSYdnw_Oswx68PjeuiEMdvoltSzwPJnlbB5gK0gBzHj4IAAK4xjALFecelXRClejzVBqRVbZPPXtiN5XHitQT6-NCfAQB_aUOSQla21R4p6uDC6xzUYhQ7L5tKRsfxos5tUqiLarYnjO5tvn2fH16eCXo_k1qFKfT1mxq-sc35AbJxugzzJvK6nlLs62UOgHoDjQfiS1JfjRxVzN2yWSoZJVYW-ycbNzZnWyheLO36GG385Ad-Reghco2USw9ipe7lvu2undfr11mli74F2oIs9Q1QaYy795nsbV-9kfcX8w2mx5Ocmi1gxsdOsWV37iinSxrS16eny0F0oX2vraJalR9Z3MYFa6-knySm3dZ_s4rZpj5IryFx509VjyOq6RaYoMm40k5i9oskRv2dbm-gpUoeze--6swYBoYifUqw4Y0hnbikIW_21BYgq5jBIeyRwB2ezOJS9ckxphZ0okfktUfnS45nUXkc0_95-a3XyYdvy7qBJ80fhQcBgbcIF2ti_Raxurep-y9fVutsWkddiszsUcnRQMo6z_X1oXrt8Zg8V03Z2b_M6bkdQ3p_MrU0ouJ7F5F5u7rkWMvXk955Im7tzfr9WcnVYzyUbooRrM_s41ZFMqzZh1gmwkQdc82IFqMfFnZ89bep7g4tv9Owkgn66w8ZgMm2bIsM7SJ6nQbJZI9abW5R16fm7BuSUQdfc32U0163kIFovBVZnzdp1kwSh32UMkkOjwVtheJfU4VS9kvQy0dFrn2j0U-MaFlRXkyt2xO8ux3oson8IyM2ZU6-kqurS6yie84bIs9Zhb1M1fwXiF473pk3XtfWFOmt-0I-VjjwcdS08olV7g9zUM0Sb-VaMJxeuFxj9BX8";	1795892954
laravel-cache-be9d4eafc46bdcc03f25094ac9d91e48c395b950	i:3;	1795827671
laravel-cache-e5d1d99908aa9e2bde19910b1521f9299c3b57b7:timer	i:1795890243;	1795890243
laravel-cache-e5d1d99908aa9e2bde19910b1521f9299c3b57b7	i:1;	1795890243
laravel-cache-7ddeba7def64e451989aa910cf58dee7	i:3;	1795866231
laravel-cache-de38cf57e402b643d6181b25207ae2ef6d9241b9:timer	i:1795867195;	1795867195
laravel-cache-de38cf57e402b643d6181b25207ae2ef6d9241b9	i:1;	1795867195
\.


--
-- Data for Name: cache_locks; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.cache_locks (key, owner, expiration) FROM stdin;
\.


--
-- Data for Name: client_restaurant_geo_optins; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.client_restaurant_geo_optins (id, client_id, restaurant_id, opted_in, radius_m, last_notified_at, created_at, updated_at, is_inside, last_entered_at, last_exited_at) FROM stdin;
3	4	38	t	500	\N	2026-10-09 14:30:48	2026-10-09 14:30:48	f	\N	\N
4	1	1	t	750	2026-11-15 22:56:50	2026-11-15 22:56:50	2026-11-15 22:56:50	t	2026-11-15 22:56:50	\N
1	4	1	t	1000	2026-11-15 22:59:21	2026-09-21 23:07:31	2026-11-15 22:59:21	t	2026-11-15 22:59:21	2026-10-24 10:29:49
2	4	28	t	500	2026-11-15 22:59:21	2026-09-24 21:47:29	2026-11-15 22:59:21	t	2026-11-15 22:59:21	2026-10-24 10:29:49
5	7	1	t	750	2026-11-27 12:25:53	2026-11-27 12:25:53	2026-11-27 12:25:53	t	2026-11-27 12:25:53	\N
\.


--
-- Data for Name: clients; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.clients (id, uuid, first_name, last_name, email, phone, password, birthdate, country, city, avatar_url, fcm_token, oauth_provider, oauth_id, phone_verified_at, created_at, updated_at) FROM stdin;
2	13ef2b98-9752-429f-b766-9f42b2f7f9c5	Othnelio	Raphaëlo Kengbo	kengboothnelioraphaelo@gmail.com	+22898472702	\N	2000-01-01	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocKd7Dv5yw38MpfabrL8n4NCknMqzHFVUpgUTcavCK1j5ZlvBxg=s96-c	\N	google	sB9QLVwBTEQEYk68itae0n5CBCk1	\N	2026-08-29 16:03:01	2026-08-29 16:03:18
3	e067dfad-4dc5-40c1-9482-c0009cb90459	Ada	\N	\N	+22890099999	$2y$12$pFVEy2WxmT9ig.yOVt9mYO67jBeaPkTDqP9g/yWBpLP9CxMqqRBR6	2026-09-01	\N	\N	\N	\N	\N	\N	\N	2026-08-29 17:03:51	2026-08-29 17:03:51
5	bf29ab61-dfe7-4a44-92aa-b76e8329d3be	moy	\N	\N	+22896932325	$2y$12$qRcBjhzv4qLy3anUUduTAeZE8RKQUHJGu4oo0dxPzCZQGkdDUby.W	2000-01-01	\N	\N	\N	\N	\N	\N	\N	2026-09-01 20:37:33	2026-09-01 20:37:33
6	cf010179-66dd-44f4-bc35-9c921953d0ac	Atilio	Kengbo	atiliokengbo3@gmail.com	+22896613000	\N	2000-01-03	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocKr-E3vc2Zypf-F0Hf5f6JsP-NEUPxAdY_NSS12EjvfgR4z=s96-c	\N	google	OS8ug4WKafeMRQ6xj8ujlC28V4o2	\N	2026-09-01 22:41:40	2026-09-01 22:41:53
7	9ef83e9f-7560-4023-96b0-c547bcad2870	Hélène	\N	helenefadjinou@gmail.com	+22899854722	\N	2000-01-01	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocLtKwJd1s-WZMbCndA_kbL3lOmHKN2Y9I58bLqL9CtGlxDMPQ=s96-c	\N	google	qEcpoSxBPoStyZEafs2Oo8MyBl83	\N	2026-09-03 10:40:25	2026-09-03 10:40:48
8	8613a33e-e7fd-4a9a-8977-652750580b63	DigitalVison	\N	digitalvisiontg@gmail.com	+22890471258	\N	2000-01-01	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocIJc905_fycdQLrkmph-Mh8Ifdc7aXQZkQXUTEzd5gHUYSagWA=s96-c	\N	google	izeuWSA77RX6xq2eMIZOOugEdHE3	\N	2026-09-03 16:04:19	2026-09-03 16:04:33
9	4fecd872-ea5b-4e08-b403-f8aa2b097a27	Otiii	\N	\N	+22899326165	$2y$12$36/slxSbW8LrciyCoA7y0.VH1IKrYVhAX3dqgA3sqflUhDKsU4YcC	2000-01-01	\N	\N	\N	\N	\N	\N	\N	2026-09-03 16:06:44	2026-09-03 16:06:44
10	f3a7adb9-3a8a-458d-a8ef-6eadfa8e6986	Dev	Kgb	kgbdev75@gmail.com	+22890147246	\N	2000-01-01	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocIshGz8rrWVCSQBTBCiS85BaMtT24i9wgpMzyQL_EIsZtzcIA=s96-c	\N	google	RpWE97nj43QrkiHH9NQ11WyS7b13	\N	2026-09-03 16:12:59	2026-09-03 16:13:14
11	87325b22-f134-4e7e-bf7b-f58d24abe3f4	KlinHome	\N	klinhome228@gmail.com	+22890147441	\N	2000-01-01	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocI1jbfgw3_ZL0hUH5ZARfI8wkETObKCefYOGaIJMhzc4G1eQQ=s96-c	\N	google	WnoVX7H8BARerInKwm5ppjySTGl2	\N	2026-09-03 16:14:45	2026-09-03 16:14:53
30	b18dc6ee-f4fb-47cd-bbc0-05a0316ac568	Eli'psy	\N	elipsychous@gmail.com	+22898472766	\N	2000-01-01	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocIvGqf_TnftA0_4fFeefJTpT5nXf0X4qVMdCgau3J_hym7YLw=s96-c	\N	google	oHVneGGqOGUqGCkfXt6CwwYl73r1	\N	2026-11-26 11:11:51	2026-11-26 11:12:05
1	cb934520-2d2d-403d-8cea-2842892d6549	Othnelio	Raphaëlo Kengbo	otidumeando@gmail.com	+22898472767	\N	2005-12-08	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocJErRnlLoBGWxTxq4LkNl3SLUV2krluyq73tZNr7NjoQA6o9aYj=s96-c	\N	google	uC5frWXsbmVq1LimJvYNesnt3Yn1	\N	2026-08-29 15:53:03	2026-08-29 15:53:17
12	09af3cf7-7a55-4062-aefa-e24d2ca7f39d	medard	\N	\N	+22897148251	$2y$12$adu7tzG.VmzepMpvdITst.Ogcf/wtypxxrXtvZxR29h0p0pbI6JM.	2001-06-01	\N	\N	\N	\N	\N	\N	\N	2026-09-05 14:07:13	2026-09-05 14:07:13
13	2455e34d-4d09-4374-a324-6d2cebb2ef90	mesard	\N	\N	+22892525158	$2y$12$Ze0JBlhX2vaMkHHevFKvG.x/H3Iub5rVVxzWGbhhFloRw6QKejB.m	2000-01-01	\N	\N	\N	\N	\N	\N	\N	2026-09-08 10:58:26	2026-09-08 10:58:26
4	f727259d-c6f3-4500-a711-6c84bf6489b4	Kokou	Médard	otidumeando+9@gmail.com	+22898472701	$2y$12$2MD6lJrG6d9X9TLSZ0uLd.3msJ0FIiGshqJcnfeHrL4GZb2NglDdS	2005-12-08	Togo	Avepozo	storage/avatars/f727259d-c6f3-4500-a711-6c84bf6489b4.jpg?v=1788992911	\N	\N	\N	\N	2026-09-01 16:19:53	2026-09-30 20:27:23
14	16fcf7db-c266-4c97-a3ab-a30157421f08	medard	\N	\N	+22896525232	$2y$12$zQUptjm4qXkPnVVoUAXmgeXmOO47nmvMgALyuZ8NOfzHDPP0l3fXm	2004-10-28	\N	\N	\N	\N	\N	\N	\N	2026-09-23 06:36:17	2026-09-23 06:36:17
15	4ee80d44-8e13-4fe1-be58-39a045716062	med	\N	\N	+22891815302	$2y$12$CXn/aTigG6TiIeK0B2JNXOKxOI0l5J8Q4kkC16hpKw2V7ehkQlK/G	2000-01-01	\N	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/avatars/4ee80d44-8e13-4fe1-be58-39a045716062.jpg?v=1791301635	\N	\N	\N	\N	2026-10-06 15:39:03	2026-10-06 15:47:15
16	ab5985c8-37c8-44fc-b482-ba364ad1b81f	popo	\N	\N	+22898718001	$2y$12$RhFZT7YtXdklgbfhmPS5PeSk18QD2e2g4Qfw2n7n3z4Tn0rivzRXi	2000-01-01	\N	\N	\N	\N	\N	\N	\N	2026-10-06 20:13:24	2026-10-06 20:13:24
17	e0eb6a0b-862b-4c08-aa8d-e3cca5a379cf	trou	\N	\N	+22890389642	$2y$12$8uY4FBR36V10.7ykU7Ax/.mv3xOCvXs.C1oplbBWMK5hcBMI3sEFe	2000-01-01	\N	\N	\N	\N	\N	\N	\N	2026-10-07 17:40:33	2026-10-07 17:40:33
18	b18020dc-4817-42b5-9031-1682778025b7	Afi	Mensah	afi.mensah.test@mivafid.com	+22890123456	$2y$12$37bqhk6aRZ7jI/3YzIiB3.7fhsGZhbLRuoBjpDTqm5mox0RINyF.6	1998-04-15	Togo	Lomé (Bè-Kpota)	\N	\N	\N	\N	2026-10-23 07:24:45	2026-10-23 07:24:45	2026-10-23 07:24:45
19	797c00b4-3f41-48a2-9eb0-ce637576e18c	Koffi	Agbeko	koffi.agbeko.test@mivafid.com	+22891234567	$2y$12$IMTH97hOwowSNEiuEFJp5ex./AopT6fGeaJ79aaghCI.hiA3rUtGy	1994-09-22	Togo	Lomé (Agoè-Nyivé)	\N	\N	\N	\N	2026-10-23 07:24:46	2026-10-23 07:24:46	2026-10-23 07:24:46
20	d11c33b8-5e8c-47e0-90fa-e73d24969679	Akossiwa	Lawson	akossiwa.lawson.test@mivafid.com	+22892345678	$2y$12$cxTabnTkJ67w5JT8M4bkKuWlOqiSLAjfddEL/q4CvnCcPFIWajPF.	2001-11-03	Togo	Lomé (Tokoin Habitat)	\N	\N	\N	\N	2026-10-23 07:24:46	2026-10-23 07:24:46	2026-10-23 07:24:46
21	d0d0f38c-9ac0-45fd-9029-b0c00b04b77f	Komla	Bruce	komla.bruce.test@mivafid.com	+22893456789	$2y$12$z2C50Y5Tz2nQs6lRGvi/H.05rvfo9waqoiScBhgJZyhud6HbM2OQS	1990-02-18	Togo	Lomé (Adidogomé)	\N	\N	\N	\N	2026-10-23 07:24:47	2026-10-23 07:24:47	2026-10-23 07:24:47
22	15678f27-cf61-4fe1-9232-f693253dd536	Essi	Trenou	essi.trenou.test@mivafid.com	+22896567890	$2y$12$ilm2IVpwEK8IKqjpR.2j/eFUaT1WA2DYYgN4o52V7PQdSBQoWGT7e	1997-07-30	Togo	Lomé (Kégué)	\N	\N	\N	\N	2026-10-23 07:24:48	2026-10-23 07:24:48	2026-10-23 07:24:48
23	bfce563d-aea3-4532-8fe4-67b495ca6810	Mawuli	Aziagba	mawuli.aziagba.test@mivafid.com	+22897678901	$2y$12$Lpa30oFz380q.9hg/rMTtONb.yukeJQtRh9zg.FVfBnPNukQMqT.W	1995-12-12	Togo	Lomé (Hedzranawoé)	\N	\N	\N	\N	2026-10-23 07:24:48	2026-10-23 07:24:48	2026-10-23 07:24:48
24	9e5730f9-6a73-48ef-bb55-d7a024364273	Senam	Gbedey	senam.gbedey.test@mivafid.com	+22898789012	$2y$12$KweJgGhhHND7fsqJaGEZceBvH4k2SUE4VW8V.W7IT5RePh4nFfP/S	2002-05-08	Togo	Lomé (Nyékonakpoé)	\N	\N	\N	\N	2026-10-23 07:24:49	2026-10-23 07:24:49	2026-10-23 07:24:49
25	e365cf33-4f05-42bf-88da-fa591663c977	Abra	Tossou	abra.tossou.test@mivafid.com	+22899890123	$2y$12$G64yTc6mbv.hDEdbNYzLe.J7iaxCkBsHuhys8B8aSGvgij3yeOzBC	1989-08-25	Togo	Lomé (Amoutiévé)	\N	\N	\N	\N	2026-10-23 07:24:49	2026-10-23 07:24:49	2026-10-23 07:24:49
26	98c01648-95b6-4cb4-b486-b7045c1d3762	Yawo	Amegan	yawo.amegan.test@mivafid.com	+22890901122	$2y$12$AdALW4WfQKlTmtgKNyL9POTioxxUwoc7QzIcRrFg7mZGkW1w0LjnW	1993-01-14	Togo	Lomé (Baguida)	\N	\N	\N	\N	2026-10-23 07:24:50	2026-10-23 07:24:50	2026-10-23 07:24:50
27	91b92a8f-5816-4cd1-b101-e1622e2cacc7	Enyonam	Foli	enyonam.foli.test@mivafid.com	+22891112233	$2y$12$DwfWP7kgTsCYw2JogKIEp.yxzn6wMpI553HgqJH2qc0xIPTOeCjLe	2000-03-27	Togo	Lomé (Casablanca)	\N	\N	\N	\N	2026-10-23 07:24:50	2026-10-23 07:24:50	2026-10-23 07:24:50
28	b91eb29b-9cbe-4e84-9272-e9acce1a79f3	Elom	Adom	elom.adom.test@mivafid.com	+22892223344	$2y$12$Ua9WFaAwUfYnmgMxU.RCg.ki1.K4s5W6BRaUTP.AIKnTm8JxdEUhG	1996-10-10	Togo	Lomé (Deckon)	\N	\N	\N	\N	2026-10-23 07:24:51	2026-10-23 07:24:51	2026-10-23 07:24:51
29	19dfbe0e-392d-41f5-b11d-340996d62f6e	Dzifa	Gbegnon	dzifa.gbegnon.test@mivafid.com	+22893334455	$2y$12$gneQ9aaPco7j1kcQczNI/uMzBOt4QEAkzEr1MdiHiFFOueCfygPYS	1991-06-19	Togo	Lomé (Bè)	\N	\N	\N	\N	2026-10-23 07:24:51	2026-10-23 07:24:51	2026-10-23 07:24:51
32	0e7e9481-c8ae-42a8-80a1-3c75e9b1927d	Matt	\N	mattmatt081205@gmail.com	+22898555555	\N	2000-01-01	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocKUEIocrYQDYRUPIIx__2zQKcK37TriUJA_kasPw6bAe9K1Kw=s96-c	\N	google	6BMLMlg61Uhs8NZpSRS9rSps6ti1	\N	2026-11-26 15:46:57	2026-11-26 15:47:07
34	b878f436-ccd5-48e2-991a-6e308dc5062a	Medard	Koudigue	medkoudigue@gmail.com	\N	\N	\N	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocKzj2_owL26IfRyA0Q6HrzG6Pr1vGG3JqQhnUd93HKpSBt6FkvI=s96-c	\N	google	V2RpCTiicZU2wLzHIOZl1jVkgf53	\N	2026-11-27 23:58:18	2026-11-27 23:58:18
33	6760d219-b9ef-44de-86d9-a5495fac56d3	Akouété	EKOUE	akoueteekoue2@gmail.com	+22890202066	\N	2000-01-01	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocJKYHhv_-jRnVltmG5_gW-2QlXknwxY7qzGRhByAzcpgYr9ww=s96-c	\N	google	izNVUQGDjmbvRXsrC4OMxrKmS5E2	\N	2026-11-26 18:44:34	2026-11-26 18:44:56
31	de7ef31a-6a28-49c3-a0b8-ab9d51aec59c	Bella	Ekoue	bellaekoue3@gmail.com	+22890202065	\N	2000-01-01	\N	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/avatars/de7ef31a-6a28-49c3-a0b8-ab9d51aec59c.jpg?v=1795720629	\N	google	7I2trBkL3lTHNNob3y1hQBVcuwA2	\N	2026-11-26 12:46:22	2026-11-26 19:17:09
35	75a3a74a-3674-47f1-b439-93c4c4d7cf72	Médard	koudigue	medardkoudigue1@gmail.com	\N	\N	\N	\N	\N	https://lh3.googleusercontent.com/a/ACg8ocJXhFpXBB48DCC2stX_OHA1G_r39zSzXaY1RwVnM-Osb7yTXQk=s96-c	\N	google	qN06XdQnu5MlXkwyOb1a4Sy25rh2	\N	2026-11-28 00:04:02	2026-11-28 00:04:02
\.


--
-- Data for Name: device_tokens; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.device_tokens (id, token, platform, last_used_at, created_at, updated_at, tokenable_type, tokenable_id) FROM stdin;
113	dBaLL5AN-D6OtEei63rgKP:APA91bEXSwyCU9GUXsYw3anXjT3eWYqsUiUfJ9Ej6wLEh29djNbcn88OZRmisRlmE7_b-CdSHXG4F-LFEC9JTbIczJKl7_zXm0SxLNAjmxhDcA0QaQL0c3s	web	2026-11-28 18:16:32	2026-11-28 00:41:10	2026-11-28 18:16:32	App\\Models\\Restaurant	50
63	e2UDWdzI2SoJFUe7mFuwuy:APA91bFIfnbBc8X43RVk6YPxeRZjVWsey43DEFfAx8vJEQaeqSmfo4uFX8_VkHLkMXSaWg0LsH0xvKe_fQpvPFAyQiXH7bvq1JN3fY5gdzMmFG9kOuhCza4	web	2026-11-26 18:47:17	2026-11-26 18:47:17	2026-11-26 18:47:17	App\\Models\\Restaurant	45
3	tok	android	\N	2026-08-29 17:03:51	2026-08-29 17:03:51	App\\Models\\Client	3
119	ddnJvdKfRmjqZ9F-MXmdRc:APA91bFWcpzUMGblBt9pAnT2HTeRqxjwrK_fxfM2ITOx6-TyCbFAOxHbxoko2_EEV0dP4bbS2v8EtrlwL3xXuvV4aIF-SHEpbOR_qZX3lZupg_oEN3JzAhk	web	2026-11-28 16:40:29	2026-11-28 11:59:07	2026-11-28 16:40:29	App\\Models\\Restaurant	28
8	fg8-fU0CQYGYEhZrBb_p-Y:APA91bHE2PGKlYRuo3qP3TsJv_FpD3m3-VI2QMhwAYbe06R1CsYtb4LAJcX4nBagtE-OM74ibMDpY3LaQ4Ru72Rwh-oLMT6y75Z3hsD9C1KjGSJLqn_f1LA	android	2026-11-13 09:15:55	2026-09-03 10:40:28	2026-11-13 09:15:55	App\\Models\\Client	7
7	c3N8VUVcQC-Ye5Ouifi1Aa:APA91bGQm3AT68rhr1AsV6-LOl41A_bRKMnnlI9fGKHG6U3EUFm89XsM6S9gXmmp5Jzt-pceHLHg3FW5q4ldHYj11yIFIAzMOA6ctgaENwIl-oTe9N80mHQ	android	2026-09-30 21:03:58	2026-09-01 22:41:41	2026-09-30 21:03:58	App\\Models\\Client	6
34	eCbMpJzZRe2-goana8daoK:APA91bH9ZfBQw92MLvwG49Gfnf7FVeoHIzsoUaGyUUatn89wAvX5idm--o0C1Knxy82FC4HWfMCXW30SyEcqFZy9a3wDuL0wQalXwblnWDaKpNZl0Ar-tTs	android	2026-10-06 20:13:26	2026-10-06 20:13:26	2026-10-06 20:13:26	App\\Models\\Client	16
37	ckNYSFaZQ5Wn3zm08XPY16:APA91bHLH-TWWvm5WcaImJ8S-66Rp1HlzktSoIjV3n2K5Gj0_8qVEkgMdi9mmu9uGXN54iClFN0gM_JDup66sWpYkUpk5Sf-W4b3VNQafn7OyfNAeK4vCC4	android	2026-11-26 13:17:55	2026-11-15 22:57:49	2026-11-26 13:17:55	App\\Models\\Client	4
57	dK-ET945qrPTxlCE_M07jp:APA91bF4RA80V1U664Z6j7j91L_jmISXo50gRK4bSXp29-Lmmcc4L0xVdnfgmqgAY5HZ9rD_Qz9xv8640OfYm5-B2yL8HYo9_nMVv35PGP5Cy2C8IuNbXE4	web	2026-11-26 16:42:20	2026-11-26 16:42:20	2026-11-26 16:42:20	App\\Models\\Restaurant	44
35	dQ2UjZ41ThGfYSXnTjReDk:APA91bEZ6SglxKbR1F4SHe9KT2rGnBaWWLQZw_UmJSS8O62RntQFD00WAT7y5CwGYFEkTR7nO-5c9jht-cV6fPRKR8itzK1bujQGjvIuFGXJ95aVgKNXIy8	android	2026-10-07 20:08:06	2026-10-07 17:40:36	2026-10-07 20:08:06	App\\Models\\Client	17
82	dBaLL5AN-D6OtEei63rgKP:APA91bGAGesA3K9jZJ_KGaR0cCkD9LDAKGXYPAFngvVTKBXOf2Bfs-fy8-X4w3ut2jWKThNosRy2t4xIYroPNR89PF16Y2dVGekXv7ZRVfFIrXiG867hOPc	web	2026-11-27 07:51:42	2026-11-26 22:38:40	2026-11-27 07:51:42	App\\Models\\Restaurant	29
31	d-oo_Ip0QfS3R9bxNC3MFm:APA91bGcsKewMLxSN0AtEAnA07Xb4RBAL_0ZOHtHRa-M6EoNlw8HdE10I8K4vT4diOdC2hG1Q9XtUVUriHaZh8ocUFfIWHGXEiZRsfCaJGGoejJY8A8rrRc	android	2026-11-27 08:15:34	2026-10-01 17:35:59	2026-11-27 08:15:34	App\\Models\\Client	4
96	de7fmr2x-FKHQcPmA3dyjQ:APA91bHF2TTun0VHLT8RClBeDJo0s78Up_3OFBG8mQzbn79jX-OrqzrNNCJ-wE8jrsZl0VbDIbHyebL_qVRHhwvokZYcUs4xV6PXIsDVG9rzHTaD_J7ANTo	web	2026-11-27 09:50:41	2026-11-27 09:50:41	2026-11-27 09:50:41	App\\Models\\Restaurant	29
104	cH_RMzzrkPu1c6JCIuUXd7:APA91bE81aYaPlMu6cVLCOnAOBnuonmvz3CGF6Qx2ONeQJ0rAGC5CrSomNGvPtPKKBDMIhQCjlBLjTWL594RTEYwgdyZlh7pC8g-bmrFBZaPBSZvO7eHJlU	web	2026-11-27 12:19:42	2026-11-27 12:19:16	2026-11-27 12:19:42	App\\Models\\Client	33
102	d0o-5yhxOrQ9J8pNkblAh3:APA91bHaSH72jLMbgBT0rNbakUjAK9F6IcwHIHHQOFQDpXep-QS_WTXxuyZ1vfeQURyN2zlBK1urFa8lQ3yAvyTlsvxlKwZl9F-jGlPh7U_iLjLfVpZSJ1k	web	2026-11-27 12:35:06	2026-11-27 12:15:33	2026-11-27 12:35:06	App\\Models\\Client	6
109	cbuR6kBWqZq28TjPwkxu6m:APA91bG6ymW9s93XKijbMlzs_Him62CQc4hRlJg5T57Flw4ASqhCbHdmVnZxibmYOq_DUdnxZLwuPZC6B_VM-tI5f6TbpEq2OpByDgQixCPDLsRbqvxPn9M	web	2026-11-27 22:57:35	2026-11-27 22:44:48	2026-11-27 22:57:35	App\\Models\\Restaurant	29
105	dYyzErRO1LCe9evoraFO2Q:APA91bF8dVtZTL3_sauhUzPFxu_EQ1ySePgHFveIrVr2G9y05nGkyrpIaxgaxsupqCzgewgmkShIhasmG6He-zeLUJxZcYvE31vljzvktIhQIFVhKDhByus	web	2026-11-27 12:25:56	2026-11-27 12:25:56	2026-11-27 12:25:56	App\\Models\\Client	7
98	dTBd6oCTYyf0B0hy69530w:APA91bH2ajB0RH7qzR1zoZPTfnB6w585kUtlTEX0mUGC5AZy612E_Dr8HshkyOGu9elVIQwkSiQrWQQ0FkW1_3mnmljqy1mIsLYAf8Ag4WLpndHeLdeZvY4	web	2026-11-27 14:17:09	2026-11-27 10:53:50	2026-11-27 14:17:09	App\\Models\\Restaurant	48
120	eSBf0ALaheeaYuwcOBMZvZ:APA91bHDiI0zOb17PF1q05CzjQ0wYpF_vYSLi1ykUO5IrHlduJaF-LrdeGYV0pubF3PqhVjW5MESilInbLCCVFrEteuei9jIrNwyJ-VAjLHpeIPqoFucL54	web	2026-11-28 12:20:30	2026-11-28 12:18:25	2026-11-28 12:20:30	App\\Models\\Restaurant	28
111	cddWYkGztOo0mp9HRQ5nZm:APA91bFoGYwwQEb2WmvAqF6yf9FiG6yARcQalRwldirq7Hrqbp1mwf4l_VLbtYSwnimxXTPZQSIA3KPTC_BVsUw1QcvIWMizy5uYBse3C9Xrf4BthiSOK8o	web	2026-11-28 10:25:56	2026-11-27 23:18:21	2026-11-28 10:25:56	App\\Models\\Restaurant	50
117	dhkvo4PnlbF6zSgJrtQywG:APA91bFe5DHoeuJFwTVEwJplczoIfndzFiLDsUQZfsIo1mEkPq3lRNk06Grv_D2c193sORks-kN3LUltbcwq-S77nFSJ9jVIKixkZx5EX5SnP59Eo2zmCQc	web	2026-11-28 12:19:46	2026-11-28 01:13:29	2026-11-28 12:19:46	App\\Models\\Client	1
\.


--
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
24	f1521786-7aa5-4360-bda9-350b1dc6e6a1	redis	default	{"uuid":"f1521786-7aa5-4360-bda9-350b1dc6e6a1","displayName":"App\\\\Events\\\\NotificationCreated","job":"Illuminate\\\\Queue\\\\CallQueuedHandler@call","maxTries":null,"maxExceptions":null,"failOnTimeout":false,"backoff":null,"timeout":null,"retryUntil":null,"deleteWhenMissingModels":false,"data":{"commandName":"Illuminate\\\\Broadcasting\\\\BroadcastEvent","command":"O:38:\\"Illuminate\\\\Broadcasting\\\\BroadcastEvent\\":18:{s:5:\\"event\\";O:30:\\"App\\\\Events\\\\NotificationCreated\\":1:{s:12:\\"notification\\";O:45:\\"Illuminate\\\\Contracts\\\\Database\\\\ModelIdentifier\\":5:{s:5:\\"class\\";s:23:\\"App\\\\Models\\\\Notification\\";s:2:\\"id\\";i:205;s:9:\\"relations\\";a:0:{}s:10:\\"connection\\";s:5:\\"pgsql\\";s:15:\\"collectionClass\\";N;}}s:5:\\"tries\\";N;s:7:\\"timeout\\";N;s:7:\\"backoff\\";N;s:13:\\"maxExceptions\\";N;s:23:\\"deleteWhenMissingModels\\";N;s:10:\\"connection\\";N;s:5:\\"queue\\";N;s:12:\\"messageGroup\\";N;s:12:\\"deduplicator\\";N;s:13:\\"debounceOwner\\";s:0:\\"\\";s:5:\\"delay\\";N;s:11:\\"afterCommit\\";N;s:10:\\"middleware\\";a:0:{}s:7:\\"chained\\";a:0:{}s:15:\\"chainConnection\\";N;s:10:\\"chainQueue\\";N;s:19:\\"chainCatchCallbacks\\";N;}","batchId":null},"createdAt":1788450294,"id":"uAINrbWU7JZzCgOjAAWj32cj9k3W69Pf","attempts":0,"delay":null}	Illuminate\\Database\\Eloquent\\ModelNotFoundException: No query results for model [App\\Models\\Notification]. in /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Database/Eloquent/Builder.php:786\nStack trace:\n#0 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(112): Illuminate\\Database\\Eloquent\\Builder->firstOrFail()\n#1 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(63): App\\Events\\NotificationCreated->restoreModel()\n#2 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesModels.php(98): App\\Events\\NotificationCreated->getRestoredPropertyValue()\n#3 [internal function]: App\\Events\\NotificationCreated->__unserialize()\n#4 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(114): unserialize()\n#5 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(71): Illuminate\\Queue\\CallQueuedHandler->getCommand()\n#6 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Jobs/Job.php(102): Illuminate\\Queue\\CallQueuedHandler->call()\n#7 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(553): Illuminate\\Queue\\Jobs\\Job->fire()\n#8 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(499): Illuminate\\Queue\\Worker->process()\n#9 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(245): Illuminate\\Queue\\Worker->runJob()\n#10 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(149): Illuminate\\Queue\\Worker->daemon()\n#11 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(132): Illuminate\\Queue\\Console\\WorkCommand->runWorker()\n#12 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): Illuminate\\Queue\\Console\\WorkCommand->handle()\n#13 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::Illuminate\\Container\\{closure}()\n#14 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#15 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#16 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Container.php(799): Illuminate\\Container\\BoundMethod::call()\n#17 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(280): Illuminate\\Container\\Container->call()\n#18 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Command/Command.php(341): Illuminate\\Console\\Command->execute()\n#19 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(249): Symfony\\Component\\Console\\Command\\Command->run()\n#20 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(1117): Illuminate\\Console\\Command->run()\n#21 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(356): Symfony\\Component\\Console\\Application->doRunCommand()\n#22 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(195): Symfony\\Component\\Console\\Application->doRun()\n#23 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Console/Kernel.php(198): Symfony\\Component\\Console\\Application->run()\n#24 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Application.php(1235): Illuminate\\Foundation\\Console\\Kernel->handle()\n#25 /home/othnelio/fcm/restaurant-loyalty-api/artisan(16): Illuminate\\Foundation\\Application->handleCommand()\n#26 {main}	2026-09-03 15:44:55
25	3f3ae796-b785-4bd3-8270-04d90521de07	redis	default	{"uuid":"3f3ae796-b785-4bd3-8270-04d90521de07","displayName":"App\\\\Events\\\\NotificationCreated","job":"Illuminate\\\\Queue\\\\CallQueuedHandler@call","maxTries":null,"maxExceptions":null,"failOnTimeout":false,"backoff":null,"timeout":null,"retryUntil":null,"deleteWhenMissingModels":false,"data":{"commandName":"Illuminate\\\\Broadcasting\\\\BroadcastEvent","command":"O:38:\\"Illuminate\\\\Broadcasting\\\\BroadcastEvent\\":18:{s:5:\\"event\\";O:30:\\"App\\\\Events\\\\NotificationCreated\\":1:{s:12:\\"notification\\";O:45:\\"Illuminate\\\\Contracts\\\\Database\\\\ModelIdentifier\\":5:{s:5:\\"class\\";s:23:\\"App\\\\Models\\\\Notification\\";s:2:\\"id\\";i:212;s:9:\\"relations\\";a:0:{}s:10:\\"connection\\";s:5:\\"pgsql\\";s:15:\\"collectionClass\\";N;}}s:5:\\"tries\\";N;s:7:\\"timeout\\";N;s:7:\\"backoff\\";N;s:13:\\"maxExceptions\\";N;s:23:\\"deleteWhenMissingModels\\";N;s:10:\\"connection\\";N;s:5:\\"queue\\";N;s:12:\\"messageGroup\\";N;s:12:\\"deduplicator\\";N;s:13:\\"debounceOwner\\";s:0:\\"\\";s:5:\\"delay\\";N;s:11:\\"afterCommit\\";N;s:10:\\"middleware\\";a:0:{}s:7:\\"chained\\";a:0:{}s:15:\\"chainConnection\\";N;s:10:\\"chainQueue\\";N;s:19:\\"chainCatchCallbacks\\";N;}","batchId":null},"createdAt":1788451489,"id":"Enc1G4HqLSwdGU9g9ijOWNXFiOIxqR0E","attempts":0,"delay":null}	Illuminate\\Database\\Eloquent\\ModelNotFoundException: No query results for model [App\\Models\\Notification]. in /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Database/Eloquent/Builder.php:786\nStack trace:\n#0 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(112): Illuminate\\Database\\Eloquent\\Builder->firstOrFail()\n#1 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(63): App\\Events\\NotificationCreated->restoreModel()\n#2 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesModels.php(98): App\\Events\\NotificationCreated->getRestoredPropertyValue()\n#3 [internal function]: App\\Events\\NotificationCreated->__unserialize()\n#4 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(114): unserialize()\n#5 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(71): Illuminate\\Queue\\CallQueuedHandler->getCommand()\n#6 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Jobs/Job.php(102): Illuminate\\Queue\\CallQueuedHandler->call()\n#7 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(553): Illuminate\\Queue\\Jobs\\Job->fire()\n#8 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(499): Illuminate\\Queue\\Worker->process()\n#9 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(245): Illuminate\\Queue\\Worker->runJob()\n#10 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(149): Illuminate\\Queue\\Worker->daemon()\n#11 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(132): Illuminate\\Queue\\Console\\WorkCommand->runWorker()\n#12 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): Illuminate\\Queue\\Console\\WorkCommand->handle()\n#13 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::Illuminate\\Container\\{closure}()\n#14 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#15 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#16 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Container.php(799): Illuminate\\Container\\BoundMethod::call()\n#17 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(280): Illuminate\\Container\\Container->call()\n#18 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Command/Command.php(341): Illuminate\\Console\\Command->execute()\n#19 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(249): Symfony\\Component\\Console\\Command\\Command->run()\n#20 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(1117): Illuminate\\Console\\Command->run()\n#21 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(356): Symfony\\Component\\Console\\Application->doRunCommand()\n#22 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(195): Symfony\\Component\\Console\\Application->doRun()\n#23 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Console/Kernel.php(198): Symfony\\Component\\Console\\Application->run()\n#24 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Application.php(1235): Illuminate\\Foundation\\Console\\Kernel->handle()\n#25 /home/othnelio/fcm/restaurant-loyalty-api/artisan(16): Illuminate\\Foundation\\Application->handleCommand()\n#26 {main}	2026-09-03 16:04:50
26	dbcc52c9-e0a0-43a1-be28-93b1c9210625	redis	default	{"uuid":"dbcc52c9-e0a0-43a1-be28-93b1c9210625","displayName":"App\\\\Events\\\\NotificationCreated","job":"Illuminate\\\\Queue\\\\CallQueuedHandler@call","maxTries":null,"maxExceptions":null,"failOnTimeout":false,"backoff":null,"timeout":null,"retryUntil":null,"deleteWhenMissingModels":false,"data":{"commandName":"Illuminate\\\\Broadcasting\\\\BroadcastEvent","command":"O:38:\\"Illuminate\\\\Broadcasting\\\\BroadcastEvent\\":18:{s:5:\\"event\\";O:30:\\"App\\\\Events\\\\NotificationCreated\\":1:{s:12:\\"notification\\";O:45:\\"Illuminate\\\\Contracts\\\\Database\\\\ModelIdentifier\\":5:{s:5:\\"class\\";s:23:\\"App\\\\Models\\\\Notification\\";s:2:\\"id\\";i:215;s:9:\\"relations\\";a:0:{}s:10:\\"connection\\";s:5:\\"pgsql\\";s:15:\\"collectionClass\\";N;}}s:5:\\"tries\\";N;s:7:\\"timeout\\";N;s:7:\\"backoff\\";N;s:13:\\"maxExceptions\\";N;s:23:\\"deleteWhenMissingModels\\";N;s:10:\\"connection\\";N;s:5:\\"queue\\";N;s:12:\\"messageGroup\\";N;s:12:\\"deduplicator\\";N;s:13:\\"debounceOwner\\";s:0:\\"\\";s:5:\\"delay\\";N;s:11:\\"afterCommit\\";N;s:10:\\"middleware\\";a:0:{}s:7:\\"chained\\";a:0:{}s:15:\\"chainConnection\\";N;s:10:\\"chainQueue\\";N;s:19:\\"chainCatchCallbacks\\";N;}","batchId":null},"createdAt":1788451641,"id":"ig45WvS2DIvNstUNhfELtc7hJYCG6klp","attempts":0,"delay":null}	Illuminate\\Database\\Eloquent\\ModelNotFoundException: No query results for model [App\\Models\\Notification]. in /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Database/Eloquent/Builder.php:786\nStack trace:\n#0 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(112): Illuminate\\Database\\Eloquent\\Builder->firstOrFail()\n#1 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(63): App\\Events\\NotificationCreated->restoreModel()\n#2 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesModels.php(98): App\\Events\\NotificationCreated->getRestoredPropertyValue()\n#3 [internal function]: App\\Events\\NotificationCreated->__unserialize()\n#4 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(114): unserialize()\n#5 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(71): Illuminate\\Queue\\CallQueuedHandler->getCommand()\n#6 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Jobs/Job.php(102): Illuminate\\Queue\\CallQueuedHandler->call()\n#7 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(553): Illuminate\\Queue\\Jobs\\Job->fire()\n#8 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(499): Illuminate\\Queue\\Worker->process()\n#9 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(245): Illuminate\\Queue\\Worker->runJob()\n#10 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(149): Illuminate\\Queue\\Worker->daemon()\n#11 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(132): Illuminate\\Queue\\Console\\WorkCommand->runWorker()\n#12 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): Illuminate\\Queue\\Console\\WorkCommand->handle()\n#13 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::Illuminate\\Container\\{closure}()\n#14 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#15 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#16 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Container.php(799): Illuminate\\Container\\BoundMethod::call()\n#17 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(280): Illuminate\\Container\\Container->call()\n#18 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Command/Command.php(341): Illuminate\\Console\\Command->execute()\n#19 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(249): Symfony\\Component\\Console\\Command\\Command->run()\n#20 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(1117): Illuminate\\Console\\Command->run()\n#21 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(356): Symfony\\Component\\Console\\Application->doRunCommand()\n#22 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(195): Symfony\\Component\\Console\\Application->doRun()\n#23 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Console/Kernel.php(198): Symfony\\Component\\Console\\Application->run()\n#24 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Application.php(1235): Illuminate\\Foundation\\Console\\Kernel->handle()\n#25 /home/othnelio/fcm/restaurant-loyalty-api/artisan(16): Illuminate\\Foundation\\Application->handleCommand()\n#26 {main}	2026-09-03 16:07:24
27	2f5b44f5-8bba-4b10-bdd2-0d73fb566dd6	redis	default	{"uuid":"2f5b44f5-8bba-4b10-bdd2-0d73fb566dd6","displayName":"App\\\\Events\\\\NotificationCreated","job":"Illuminate\\\\Queue\\\\CallQueuedHandler@call","maxTries":null,"maxExceptions":null,"failOnTimeout":false,"backoff":null,"timeout":null,"retryUntil":null,"deleteWhenMissingModels":false,"data":{"commandName":"Illuminate\\\\Broadcasting\\\\BroadcastEvent","command":"O:38:\\"Illuminate\\\\Broadcasting\\\\BroadcastEvent\\":18:{s:5:\\"event\\";O:30:\\"App\\\\Events\\\\NotificationCreated\\":1:{s:12:\\"notification\\";O:45:\\"Illuminate\\\\Contracts\\\\Database\\\\ModelIdentifier\\":5:{s:5:\\"class\\";s:23:\\"App\\\\Models\\\\Notification\\";s:2:\\"id\\";i:218;s:9:\\"relations\\";a:0:{}s:10:\\"connection\\";s:5:\\"pgsql\\";s:15:\\"collectionClass\\";N;}}s:5:\\"tries\\";N;s:7:\\"timeout\\";N;s:7:\\"backoff\\";N;s:13:\\"maxExceptions\\";N;s:23:\\"deleteWhenMissingModels\\";N;s:10:\\"connection\\";N;s:5:\\"queue\\";N;s:12:\\"messageGroup\\";N;s:12:\\"deduplicator\\";N;s:13:\\"debounceOwner\\";s:0:\\"\\";s:5:\\"delay\\";N;s:11:\\"afterCommit\\";N;s:10:\\"middleware\\";a:0:{}s:7:\\"chained\\";a:0:{}s:15:\\"chainConnection\\";N;s:10:\\"chainQueue\\";N;s:19:\\"chainCatchCallbacks\\";N;}","batchId":null},"createdAt":1788452001,"id":"EDvFBiYCFjW244wxk2kdauoVvznFCKbT","attempts":0,"delay":null}	Illuminate\\Database\\Eloquent\\ModelNotFoundException: No query results for model [App\\Models\\Notification]. in /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Database/Eloquent/Builder.php:786\nStack trace:\n#0 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(112): Illuminate\\Database\\Eloquent\\Builder->firstOrFail()\n#1 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(63): App\\Events\\NotificationCreated->restoreModel()\n#2 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesModels.php(98): App\\Events\\NotificationCreated->getRestoredPropertyValue()\n#3 [internal function]: App\\Events\\NotificationCreated->__unserialize()\n#4 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(114): unserialize()\n#5 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(71): Illuminate\\Queue\\CallQueuedHandler->getCommand()\n#6 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Jobs/Job.php(102): Illuminate\\Queue\\CallQueuedHandler->call()\n#7 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(553): Illuminate\\Queue\\Jobs\\Job->fire()\n#8 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(499): Illuminate\\Queue\\Worker->process()\n#9 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(245): Illuminate\\Queue\\Worker->runJob()\n#10 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(149): Illuminate\\Queue\\Worker->daemon()\n#11 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(132): Illuminate\\Queue\\Console\\WorkCommand->runWorker()\n#12 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): Illuminate\\Queue\\Console\\WorkCommand->handle()\n#13 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::Illuminate\\Container\\{closure}()\n#14 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#15 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#16 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Container.php(799): Illuminate\\Container\\BoundMethod::call()\n#17 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(280): Illuminate\\Container\\Container->call()\n#18 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Command/Command.php(341): Illuminate\\Console\\Command->execute()\n#19 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(249): Symfony\\Component\\Console\\Command\\Command->run()\n#20 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(1117): Illuminate\\Console\\Command->run()\n#21 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(356): Symfony\\Component\\Console\\Application->doRunCommand()\n#22 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(195): Symfony\\Component\\Console\\Application->doRun()\n#23 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Console/Kernel.php(198): Symfony\\Component\\Console\\Application->run()\n#24 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Application.php(1235): Illuminate\\Foundation\\Console\\Kernel->handle()\n#25 /home/othnelio/fcm/restaurant-loyalty-api/artisan(16): Illuminate\\Foundation\\Application->handleCommand()\n#26 {main}	2026-09-03 16:13:22
28	fcd0fb99-d4a1-47ca-b47c-70b12ad7d96f	redis	default	{"uuid":"fcd0fb99-d4a1-47ca-b47c-70b12ad7d96f","displayName":"App\\\\Events\\\\NotificationCreated","job":"Illuminate\\\\Queue\\\\CallQueuedHandler@call","maxTries":null,"maxExceptions":null,"failOnTimeout":false,"backoff":null,"timeout":null,"retryUntil":null,"deleteWhenMissingModels":false,"data":{"commandName":"Illuminate\\\\Broadcasting\\\\BroadcastEvent","command":"O:38:\\"Illuminate\\\\Broadcasting\\\\BroadcastEvent\\":18:{s:5:\\"event\\";O:30:\\"App\\\\Events\\\\NotificationCreated\\":1:{s:12:\\"notification\\";O:45:\\"Illuminate\\\\Contracts\\\\Database\\\\ModelIdentifier\\":5:{s:5:\\"class\\";s:23:\\"App\\\\Models\\\\Notification\\";s:2:\\"id\\";i:221;s:9:\\"relations\\";a:0:{}s:10:\\"connection\\";s:5:\\"pgsql\\";s:15:\\"collectionClass\\";N;}}s:5:\\"tries\\";N;s:7:\\"timeout\\";N;s:7:\\"backoff\\";N;s:13:\\"maxExceptions\\";N;s:23:\\"deleteWhenMissingModels\\";N;s:10:\\"connection\\";N;s:5:\\"queue\\";N;s:12:\\"messageGroup\\";N;s:12:\\"deduplicator\\";N;s:13:\\"debounceOwner\\";s:0:\\"\\";s:5:\\"delay\\";N;s:11:\\"afterCommit\\";N;s:10:\\"middleware\\";a:0:{}s:7:\\"chained\\";a:0:{}s:15:\\"chainConnection\\";N;s:10:\\"chainQueue\\";N;s:19:\\"chainCatchCallbacks\\";N;}","batchId":null},"createdAt":1788452108,"id":"nhIpuJkx7wFjB1cGeo5YCPF55Wj6O8kV","attempts":0,"delay":null}	Illuminate\\Database\\Eloquent\\ModelNotFoundException: No query results for model [App\\Models\\Notification]. in /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Database/Eloquent/Builder.php:786\nStack trace:\n#0 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(112): Illuminate\\Database\\Eloquent\\Builder->firstOrFail()\n#1 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesAndRestoresModelIdentifiers.php(63): App\\Events\\NotificationCreated->restoreModel()\n#2 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/SerializesModels.php(98): App\\Events\\NotificationCreated->getRestoredPropertyValue()\n#3 [internal function]: App\\Events\\NotificationCreated->__unserialize()\n#4 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(114): unserialize()\n#5 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(71): Illuminate\\Queue\\CallQueuedHandler->getCommand()\n#6 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Jobs/Job.php(102): Illuminate\\Queue\\CallQueuedHandler->call()\n#7 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(553): Illuminate\\Queue\\Jobs\\Job->fire()\n#8 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(499): Illuminate\\Queue\\Worker->process()\n#9 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(245): Illuminate\\Queue\\Worker->runJob()\n#10 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(149): Illuminate\\Queue\\Worker->daemon()\n#11 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(132): Illuminate\\Queue\\Console\\WorkCommand->runWorker()\n#12 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): Illuminate\\Queue\\Console\\WorkCommand->handle()\n#13 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::Illuminate\\Container\\{closure}()\n#14 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#15 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#16 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Container/Container.php(799): Illuminate\\Container\\BoundMethod::call()\n#17 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(280): Illuminate\\Container\\Container->call()\n#18 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Command/Command.php(341): Illuminate\\Console\\Command->execute()\n#19 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Console/Command.php(249): Symfony\\Component\\Console\\Command\\Command->run()\n#20 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(1117): Illuminate\\Console\\Command->run()\n#21 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(356): Symfony\\Component\\Console\\Application->doRunCommand()\n#22 /home/othnelio/fcm/restaurant-loyalty-api/vendor/symfony/console/Application.php(195): Symfony\\Component\\Console\\Application->doRun()\n#23 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Console/Kernel.php(198): Symfony\\Component\\Console\\Application->run()\n#24 /home/othnelio/fcm/restaurant-loyalty-api/vendor/laravel/framework/src/Illuminate/Foundation/Application.php(1235): Illuminate\\Foundation\\Console\\Kernel->handle()\n#25 /home/othnelio/fcm/restaurant-loyalty-api/artisan(16): Illuminate\\Foundation\\Application->handleCommand()\n#26 {main}	2026-09-03 16:15:10
\.


--
-- Data for Name: job_batches; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.job_batches (id, name, total_jobs, pending_jobs, failed_jobs, failed_job_ids, options, cancelled_at, created_at, finished_at) FROM stdin;
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.jobs (id, queue, payload, attempts, reserved_at, available_at, created_at) FROM stdin;
\.


--
-- Data for Name: loyalty_cards; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.loyalty_cards (id, client_id, restaurant_id, loyalty_program_id, card_code, qr_token, progress, cashback_balance_fcfa, vip_tier, status, last_activity_at, created_at, updated_at, completed_at, max_level_name, max_level_order, max_level_reached_at, cycles_completed, referral_code, referral_qr_token) FROM stdin;
2	1	2	2	VZBAENEJ	96e91f1a-b576-46a9-b5da-c18942df2bc2	{"stamps_current":0}	0.00	\N	active	\N	2026-08-29 16:00:18	2026-08-29 16:00:18	\N	\N	\N	\N	0	HHHRZBCM	b61edc11-3cbf-48c2-bd28-69eb87b0c94c
3	2	2	2	A765IF6R	d3f8f769-6fd1-42fa-a3af-75aa92b14dae	{"stamps_current":0}	0.00	\N	active	\N	2026-08-29 16:03:30	2026-08-29 16:03:30	\N	\N	\N	\N	0	G6JMZJL1	ffb7d8a0-737b-485c-aa9f-57a54612deb6
4	2	1	1	NLJUBVK4	e080fe1c-f24c-4c63-a45b-c7b422424cba	{"stamps_current":1}	0.00	\N	active	2026-08-29 16:06:41	2026-08-29 16:04:44	2026-08-29 16:06:41	\N	\N	\N	\N	0	2OXEAQAY	68d24fb0-d428-436f-9e30-cfc5da611cff
5	3	3	3	PZ4E9ZWD	315b5b5d-403e-457f-8e24-bb4ee0d950e8	{"stamps_current":0}	0.00	\N	active	\N	2026-08-29 17:03:51	2026-08-29 17:03:51	\N	\N	\N	\N	0	SKIW9YAF	c916bc91-a95e-4103-8fb4-09faa06c80f8
20	11	17	17	SRFFYVB8	8c199c94-0cab-4b01-960b-99117e89dca6	{"stamps_current":0}	0.00	\N	active	\N	2026-09-03 16:15:08	2026-09-03 16:15:08	\N	\N	\N	\N	0	RASMYV2A	4072862b-a932-4cef-b913-f25f002d161c
1	1	1	1	HMKKLCXN	2692b5ab-a3a6-4f38-b07a-febab84ae354	{"stamps_current":9}	0.00	\N	active	2026-09-01 00:01:15	2026-08-29 15:58:49	2026-09-01 00:01:15	\N	\N	\N	\N	2	GYJJCGXY	9789da30-17be-4b77-890d-fc4a2b47274c
8	4	11	11	ZTUL4LYJ	09de41ea-3286-47f1-83f4-141da21ca0bd	{"stamps_current":0}	0.00	\N	active	2026-09-02 05:01:52	2026-09-01 16:25:12	2026-09-02 05:01:52	\N	Bronze	1	2026-09-01 16:28:39	0	FGLPZL5T	0e34757b-d860-47a8-82e8-95ccf06a36a7
23	18	28	28	RDGVDA7Z	d869d293-c1e6-497e-9d42-96da10a13fbd	{"stamps_current":8}	0.00	\N	active	2026-10-22 04:49:45	2026-10-02 05:24:45	2026-10-22 04:49:45	\N	\N	\N	\N	0	UOEO3UXA	7cb41781-871d-4190-aea6-a251ab3ae961
14	7	1	1	M8NFWWZV	068d812a-c8e1-4b3e-9fbe-343b8f1b1754	{"stamps_current":1}	0.00	\N	active	2026-09-10 17:13:50	2026-09-03 10:41:07	2026-09-10 17:13:50	\N	\N	\N	\N	0	GGDUCRVO	473f8bea-1e9d-4d60-9ec6-7c634aed28fb
24	19	28	28	OHCISV3W	5e86905a-1190-4f28-b6da-5ec3e942e821	{"stamps_current":10}	0.00	\N	reward_available	2026-10-23 06:16:46	2026-09-24 23:24:46	2026-10-23 06:16:46	\N	\N	\N	\N	0	9MUXYRRC	e9832669-056c-4dc4-aeed-0fa7ab529496
25	20	28	28	F7P3EOLQ	bb421a46-6fe1-4254-a226-d5b4a050882a	{"stamps_current":4}	0.00	\N	active	2026-10-22 04:26:46	2026-09-13 01:24:46	2026-10-22 04:26:46	\N	\N	\N	\N	1	5CPYZNTB	b30f5d79-8223-40cc-beae-3b7e0ff5af92
7	4	2	2	3QNASJLZ	fd380440-d0ee-4731-8eb7-7f620b16560e	{"stamps_current":3}	0.00	\N	active	2026-09-01 16:22:40	2026-09-01 16:22:18	2026-09-01 16:22:40	\N	\N	\N	\N	0	1KCDOR3J	fa45e207-0815-4d46-b81e-5eac9d7fba7e
32	27	28	28	KSMF4FTB	935baeac-cf23-4809-b29d-c475afb2fbe1	{"stamps_current":6}	0.00	\N	active	2026-10-22 05:01:50	2026-10-07 01:24:50	2026-10-22 05:01:50	\N	\N	\N	\N	0	ELPE1JQ4	46cc1b79-f686-47c6-8049-fe4e5c82f824
26	21	28	28	1MQKNOUU	f8d85ada-66c2-4a19-947a-e5e6fedc437f	{"stamps_current":5}	0.00	\N	active	2026-10-21 04:28:47	2026-10-08 02:24:47	2026-10-21 04:28:47	\N	\N	\N	\N	0	E3FMIUBN	a8e9fe3a-e409-4b68-88d9-8fcd8a24abde
27	22	28	28	LCFYJZDK	ee1ddec6-bd61-4cfd-97a4-93148d396f9e	{"stamps_current":3}	0.00	\N	active	2026-10-21 07:05:48	2026-10-13 04:24:48	2026-10-21 07:05:48	\N	\N	\N	\N	0	TVBWGBVL	099c3633-e741-4d22-b21f-87c7633db3b2
28	23	28	28	W9L7LYTY	636a3f8c-82e0-41be-b789-4416dcfdb97b	{"stamps_current":1}	0.00	\N	active	2026-10-22 06:45:49	2026-10-22 04:24:49	2026-10-22 06:45:49	\N	\N	\N	\N	0	H7TQT34U	cecb423d-3411-498e-abfe-1c7a65ec9cfa
9	4	12	12	3K1NLTHV	de33a6d0-3643-4ea4-9c68-639d07ec23f6	{"stamps_current":0}	1127.50	\N	active	2026-09-01 16:32:23	2026-09-01 16:30:56	2026-09-01 16:32:23	\N	\N	\N	\N	0	NM6YXNEA	a1324a83-e12b-41e8-b461-6038f36026e4
10	4	13	13	EBNEPBUS	b759c4f7-6409-4361-a2ec-61d57b47b895	{"stamps_current":0}	800.00	\N	active	2026-09-01 16:39:51	2026-09-01 16:34:34	2026-09-01 16:39:51	\N	\N	\N	\N	0	4WAADJ2T	70e45a6f-fe8a-4752-a5de-cef15f12a623
11	4	14	14	K6AVKMJO	67797d12-f754-4528-9cb0-edbd9e830c98	{"stamps_current":0}	1000.00	\N	active	2026-09-01 16:45:37	2026-09-01 16:42:50	2026-09-01 16:45:37	\N	\N	\N	\N	0	QUYQOOKU	86d48f82-6cea-4e7d-8022-78e746e949c5
29	24	28	28	1W6JPA1R	76e324ee-cec2-4df4-8914-55935074bfcd	{"stamps_current":0}	0.00	\N	active	2026-10-22 23:24:49	2026-10-22 07:24:49	2026-10-22 23:24:49	\N	\N	\N	\N	0	FGWO27V6	e883a702-fe2a-4969-ac1e-21ccbd258bb4
6	4	1	1	L28REO46	3ca95313-9863-4dfc-8630-8758b3132fab	{"stamps_current":5}	0.00	\N	active	2026-10-01 15:34:21	2026-09-01 16:20:09	2026-10-01 15:34:21	\N	\N	\N	\N	1	5R3V9VLW	854b5a0a-72e5-4bcd-b6ae-69e0369532c9
30	25	28	28	ITZQFZT2	386aed7c-4035-4379-a81b-5000c972803b	{"stamps_current":2}	0.00	\N	active	2026-09-11 06:59:49	2026-09-02 23:24:49	2026-09-11 06:59:49	\N	\N	\N	\N	0	Z9UPZVMB	516010f2-b379-45b4-8b7c-59ae31af8325
12	4	15	15	EPA3YBHP	241d0457-0f9a-4e29-b667-cf4a650465f7	{"stamps_current":1100}	0.00	\N	reward_available	2026-09-01 16:52:28	2026-09-01 16:49:39	2026-09-01 16:52:28	\N	Or	3	2026-09-01 16:52:28	1	QOTDMKUV	dde7a7bc-8b6c-498f-8717-318cc7018a74
13	6	15	15	T5NBYJTN	2667326f-788c-4a2d-bc0b-e976928815e5	{"stamps_current":0}	0.00	\N	active	\N	2026-09-01 22:42:44	2026-09-01 22:42:44	\N	\N	\N	\N	0	F8PDCREE	60691284-d10f-4051-ad4d-a9dc251dc782
15	4	17	17	KPHR2WX8	fdd23d4d-3be7-4ab8-9776-f3d5054a5651	{"stamps_current":0}	0.00	\N	active	\N	2026-09-03 15:41:00	2026-09-03 15:41:00	\N	\N	\N	\N	0	JVXWOIRH	c6f853ba-07d8-4f13-b814-74bbf5ef8d2d
16	1	17	17	K0PZRXTJ	7a67d354-74f1-4faa-b564-ce2b96b5a8b7	{"stamps_current":0}	900.00	\N	active	2026-09-03 15:47:25	2026-09-03 15:44:54	2026-09-03 15:47:25	\N	\N	\N	\N	0	PN6CZKEA	d8f23b62-b25c-4947-9bbe-fef3d389645b
17	8	17	17	NVNYDGGV	45f56472-61dc-4c56-a742-21ac77436a8a	{"stamps_current":0}	0.00	\N	active	\N	2026-09-03 16:04:49	2026-09-03 16:04:49	\N	\N	\N	\N	0	Q0MG2HHJ	6ee6f933-4194-4ee5-aae8-1ba924139007
18	9	17	17	YMAH6IWJ	2ed6da54-2f27-44cd-8864-d8d38d8060b6	{"stamps_current":0}	0.00	\N	active	\N	2026-09-03 16:07:21	2026-09-03 16:07:21	\N	\N	\N	\N	0	JMYXA3GZ	a15afeca-5cc0-4119-bf46-8f12f33b7dda
19	10	17	17	MS0USIRI	8c4c2f1a-5997-4f49-ac89-2ebc8026045e	{"stamps_current":0}	0.00	\N	active	\N	2026-09-03 16:13:21	2026-09-03 16:13:21	\N	\N	\N	\N	0	0BLCLJOI	b4a53e6d-a6ef-4779-8240-bf02423b4a4f
22	4	38	30	ICIDPLEQ	2a7c6aac-cd10-4556-bcf2-b79db963dfeb	{"stamps_current":1}	0.00	\N	active	2026-10-01 17:44:27	2026-10-01 17:43:15	2026-10-01 17:44:27	\N	\N	\N	\N	0	YEJXQTWF	d9bedd5d-94d9-4d3c-be8b-7b809ffb3502
21	4	28	28	CLLMKPFS	367ad673-2b86-4451-8a9e-1d10914038d8	{"stamps_current":2}	0.00	\N	active	2026-10-01 17:51:18	2026-09-23 22:33:28	2026-10-01 17:51:18	\N	\N	\N	\N	0	U1C5LXUR	4fac2dc2-34a1-4882-a8e3-b53d4f5cdec9
31	26	28	28	SVEQZINC	d73d2227-49d9-45c2-adc4-e1dd88798890	{"stamps_current":7}	0.00	\N	active	2026-10-23 06:18:50	2026-10-04 23:24:50	2026-10-23 06:18:50	\N	\N	\N	\N	0	UUN5AILO	4e925bf4-a7dc-4bb2-92bd-986a319f1bd4
33	28	28	28	RKYOTYZC	eb5ec372-7f67-4a74-a02e-70cbaedd5528	{"stamps_current":4}	0.00	\N	active	2026-10-21 05:43:51	2026-10-09 00:24:51	2026-10-21 05:43:51	\N	\N	\N	\N	0	U8OBYUPA	9f7e4ab2-9954-4e69-9043-43076f61f596
34	29	28	28	O43YUQEW	b6ce7bb2-63db-40ca-bd90-6db53a119e09	{"stamps_current":2}	0.00	\N	active	2026-10-23 05:09:51	2026-08-24 01:24:51	2026-10-23 05:09:51	\N	\N	\N	\N	2	RIB8BLZB	c0c34a8b-afbe-492a-b4bc-a852dc2b284e
36	30	28	28	QLQFUR9S	7086a381-9be3-4d90-8c8b-2f840b9d6f97	{"stamps_current":0}	0.00	\N	active	\N	2026-11-26 11:18:42	2026-11-26 11:18:42	\N	\N	\N	\N	0	RPE7VPHO	be2ab324-2c02-4278-b0f2-4af4353db9e7
35	30	1	1	YATIMEYM	a850d7fc-2540-4967-9d68-333377ed5edd	{"stamps_current":2}	0.00	\N	active	2026-11-26 11:32:32	2026-11-26 11:12:07	2026-11-26 11:32:32	\N	\N	\N	\N	0	XHVQZLKA	ba7c5651-96fb-4558-b92a-4fb1c8d41c58
52	1	28	28	QSGBQGAF	c62992f4-3ca2-4622-af43-ae631091bf54	{"stamps_current":0}	0.00	\N	active	\N	2026-11-28 12:19:36	2026-11-28 12:19:36	\N	\N	\N	\N	0	S2PLITAT	e89df159-b030-4ffb-a320-16dc59729ee2
53	35	51	39	8XGYGZME	276f7aec-455d-4ef7-957e-fcf513cb8b93	{"stamps_current":0}	0.00	\N	active	\N	2026-11-28 18:10:45	2026-11-28 18:10:45	\N	\N	\N	\N	0	MITDF8KJ	e36ed40e-cce3-43d4-a587-4e0c542c2692
37	31	44	31	R8NVBOTQ	be3ad819-3f32-4708-9c6e-8fbc31c78316	{"stamps_current":3}	0.00	\N	active	2026-11-26 12:54:15	2026-11-26 12:46:54	2026-11-26 12:54:15	\N	\N	\N	\N	0	UJDXGZW1	b14d474d-3f02-43bc-86ab-de6dfd361d95
38	31	28	28	E2YE5OR1	2f0ca5d5-649f-4963-b813-8aa9b1d8f113	{"stamps_current":2}	0.00	\N	active	2026-11-26 13:16:32	2026-11-26 13:15:38	2026-11-26 13:16:32	\N	\N	\N	\N	0	JU8GHJXV	2fd797ee-6f7c-4aa2-8abb-8a2a82a85bdd
39	32	28	28	NW2COYVH	8d6d4ed7-cb15-4565-a1b8-e4454da19744	{"stamps_current":0}	0.00	\N	active	\N	2026-11-26 15:47:42	2026-11-26 15:47:42	\N	\N	\N	\N	0	KYNLENFT	2c559c9f-7c38-4f50-920a-180963e98e88
40	33	45	32	SSVZYLYA	b2f0acd5-de04-4b80-8d7a-10e9dc0ee09a	{"stamps_current":1}	0.00	\N	active	2026-11-26 18:46:13	2026-11-26 18:44:35	2026-11-26 18:46:13	\N	\N	\N	\N	0	VAPIL9EL	532a5744-5c19-47c4-af1c-dac6296e3c85
41	31	29	33	QDJ5NKZ9	9ceb7b1d-f836-425d-b03a-3a0ad1163d14	{"stamps_current":3}	0.00	\N	active	2026-11-26 19:52:34	2026-11-26 19:51:55	2026-11-26 19:52:34	\N	\N	\N	\N	0	L5NGY31H	3a2526b6-02b4-4abf-8c30-4e98f6970bc2
42	32	29	33	DDG98PDQ	2f41e401-e3bb-4571-9b17-037438868cb0	{"stamps_current":0}	0.00	\N	active	\N	2026-11-26 21:10:14	2026-11-26 21:10:14	\N	\N	\N	\N	0	8JM5B0BL	728cd471-100c-472b-a236-fcace63538fd
43	32	46	34	5AFRV7HW	dc2ccb60-cdb4-41c2-8b7f-9720eaca003d	{"stamps_current":1}	0.00	\N	active	2026-11-26 22:57:52	2026-11-26 22:57:07	2026-11-26 22:57:52	\N	\N	\N	\N	0	RBBQZCHX	1fbb917e-cb4e-4611-a1ae-97bbddbb5a45
44	6	29	33	DVHQLDG9	73346cd9-77c2-4483-a595-4d027663d5dc	{"stamps_current":0}	0.00	\N	active	\N	2026-11-27 10:08:09	2026-11-27 10:08:09	\N	\N	\N	\N	0	KPJRL5ND	f13ac66d-0d98-4a0f-ab51-960f6bcccec3
45	6	48	36	ZJAARHVN	47162a7c-245c-45e5-920c-fed8f1925b88	{"stamps_current":0}	0.00	\N	active	\N	2026-11-27 10:53:06	2026-11-27 10:53:06	\N	\N	\N	\N	0	QFMMWYZT	d9b04009-01ba-4974-99b3-a92c2b5630b6
46	33	48	36	TO7W2NLJ	0b607c85-51c9-4298-bac2-5c69d79a2792	{"stamps_current":0}	0.00	\N	active	\N	2026-11-27 11:01:38	2026-11-27 11:01:38	\N	\N	\N	\N	0	SPPQ3PFY	2b832bac-d33e-4b80-bd77-bb0a2c999635
47	7	48	36	FZN50FQ6	869fc1d6-4603-4988-86d7-7471d60de8c8	{"stamps_current":0}	0.00	\N	active	\N	2026-11-27 11:21:51	2026-11-27 11:21:51	\N	\N	\N	\N	0	K2HWGYAP	7ddbcbff-a439-47ad-9732-487835e6156d
48	31	50	38	XZUM7CJW	e55e3f16-4ed2-47ac-ba97-f0e3f76a1539	{"stamps_current":0}	0.00	\N	active	\N	2026-11-27 23:49:33	2026-11-27 23:49:33	\N	\N	\N	\N	0	OJUDS32U	165c043b-0e3a-446e-94c3-ee4f3c8ab7d2
49	35	50	38	NYZDN64S	807010e5-4c0e-4b13-abaf-ed2bb12cf2e0	{"stamps_current":0}	0.00	\N	active	\N	2026-11-28 00:08:47	2026-11-28 00:08:47	\N	\N	\N	\N	0	KLDJJZ9H	ee541a3b-318e-4fe6-81e6-ff713ac5825f
50	1	50	38	3M3IFWZB	5bf598ed-b9fe-40de-97c0-d042b385d438	{"stamps_current":0}	0.00	\N	active	\N	2026-11-28 01:14:22	2026-11-28 01:14:22	\N	\N	\N	\N	0	QJ9X1RCA	0ad51637-cbc5-450b-9da0-004e5a3d7797
51	1	51	39	BM5IED50	c64a6867-470f-447a-bc52-406efb5a8d39	{"stamps_current":0}	0.00	\N	reward_available	2026-11-28 11:40:18	2026-11-28 10:29:17	2026-11-28 11:40:18	\N	\N	\N	\N	1	OIL29P7V	9219d908-309e-4cae-8646-d0709402e529
\.


--
-- Data for Name: loyalty_program_tiers; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.loyalty_program_tiers (id, loyalty_program_id, "order", goal, level_name, reward_description, validity_days, created_at, updated_at, reveal_reward, icon_key) FROM stdin;
1	1	1	10	\N	1 café offert	\N	2026-08-29 15:58:44	2026-08-29 15:58:44	t	\N
2	2	1	10	\N	1 café offert	\N	2026-08-29 16:00:14	2026-08-29 16:00:14	t	\N
3	5	1	100	\N	Bon d'achat de 2 000 FCFA	\N	2026-08-31 19:24:03	2026-08-31 19:24:03	t	\N
4	6	1	10	\N	1 café offert	\N	2026-08-31 19:48:27	2026-08-31 19:48:27	t	\N
5	7	1	10	\N	1 café offert	\N	2026-08-31 20:07:13	2026-08-31 20:07:13	t	\N
6	8	1	10	\N	1 café offert	\N	2026-08-31 20:13:00	2026-08-31 20:13:00	t	\N
7	9	1	10	\N	1 café offert	\N	2026-08-31 20:24:37	2026-08-31 20:24:37	t	\N
8	10	1	15	\N	1 café offert	\N	2026-08-31 22:50:06	2026-08-31 22:50:06	t	\N
9	11	1	100	Bronze	Bon d'achat de 2 000 FCFA	\N	2026-09-01 16:25:09	2026-09-01 16:26:51	t	\N
10	11	2	600	Argent	Une nuitée offert	20	2026-09-01 16:26:51	2026-09-01 16:26:51	f	\N
11	11	3	1100	Or	Service de chambre gratuit	3	2026-09-01 16:27:38	2026-09-01 16:27:38	t	\N
12	13	1	500	Bronze	\N	\N	2026-09-01 16:39:18	2026-09-01 16:39:18	t	\N
13	13	2	1500	Argent	\N	\N	2026-09-01 16:39:18	2026-09-01 16:39:18	t	\N
14	13	3	2000	Or	\N	\N	2026-09-01 16:39:18	2026-09-01 16:39:18	t	\N
15	13	4	2500	Platine	\N	\N	2026-09-01 16:39:18	2026-09-01 16:39:18	t	\N
16	13	5	3000	Fidèle	\N	\N	2026-09-01 16:39:18	2026-09-01 16:39:18	t	\N
17	13	6	3500	Habitué	\N	\N	2026-09-01 16:39:18	2026-09-01 16:39:18	t	local_fire_department
18	13	7	4000	VIP	\N	\N	2026-09-01 16:39:18	2026-09-01 16:39:18	t	favorite
19	14	1	1000	Bronze	1 Parfum gratuit	10	2026-09-01 16:45:06	2026-09-01 16:45:06	t	\N
20	14	2	3000	Argent	Princesse traitement 🧚‍♀️	\N	2026-09-01 16:45:06	2026-09-01 16:45:06	t	\N
21	14	3	3500	Or	Massage gratuit inclus	\N	2026-09-01 16:45:06	2026-09-01 16:45:06	t	\N
22	15	1	100	Bronze	Bon d'achat de 2 000 FCFA	\N	2026-09-01 16:49:36	2026-09-01 16:50:28	t	\N
23	15	2	600	Argent	1 café offert	\N	2026-09-01 16:50:28	2026-09-01 16:50:28	t	\N
24	15	3	1100	Or	1 Dessert Gratuit	\N	2026-09-01 16:50:49	2026-09-01 16:50:49	t	\N
25	15	4	1600	Platine	1 Plat gratuit	\N	2026-09-01 16:51:36	2026-09-01 16:51:36	f	\N
26	15	5	2100	Fidèle	Accès VIP	\N	2026-09-01 16:51:36	2026-09-01 16:53:19	f	\N
27	16	1	100	\N	1 café offert	\N	2026-09-02 15:10:28	2026-09-02 15:10:28	t	\N
28	20	1	10	\N	1 café offert	\N	2026-09-03 21:26:24	2026-09-03 21:26:24	t	\N
29	21	1	10	\N	1 café offert	\N	2026-09-03 21:33:47	2026-09-03 21:33:47	t	\N
30	22	1	15	\N	1 café offert	\N	2026-09-05 14:38:53	2026-09-05 14:38:53	t	\N
31	23	1	10	\N	1 café offert	\N	2026-09-05 22:04:02	2026-09-05 22:04:02	t	\N
32	24	1	10	\N	1 café offert	\N	2026-09-05 22:05:43	2026-09-05 22:05:43	t	\N
33	25	1	10	\N	1 café offert	\N	2026-09-08 09:34:28	2026-09-08 09:34:28	t	\N
34	26	1	100	\N	Bon d'achat de 2 000 FCFA	\N	2026-09-08 09:44:44	2026-09-08 09:44:44	t	\N
35	27	1	15	\N	1 café offert	\N	2026-09-08 20:36:10	2026-09-08 20:36:10	t	\N
36	28	1	10	\N	1 café offert	\N	2026-09-23 22:27:13	2026-09-23 22:27:13	t	\N
37	29	1	10	\N	1 café offert	\N	2026-10-01 15:41:15	2026-10-01 15:41:15	t	\N
38	30	1	10	\N	1 café offert	\N	2026-10-01 17:41:05	2026-10-01 17:41:05	t	\N
39	31	1	5	\N	Une course Karting en bonus	\N	2026-11-26 12:40:22	2026-11-26 12:40:22	t	\N
40	32	1	5	\N	1 café offert	\N	2026-11-26 18:41:06	2026-11-26 18:41:06	t	\N
41	33	1	10	\N	1 café offert	\N	2026-11-26 19:50:47	2026-11-26 19:50:47	t	\N
42	34	1	12	\N	1 café offert	\N	2026-11-26 22:56:02	2026-11-26 22:56:02	t	\N
43	36	1	10	\N	1 café offert	\N	2026-11-27 10:52:45	2026-11-27 10:52:45	t	\N
44	37	1	10	\N	1 café offert	\N	2026-11-27 23:47:34	2026-11-27 23:47:34	t	\N
45	38	1	10	\N	1 café offert	\N	2026-11-27 23:47:43	2026-11-27 23:47:43	t	\N
46	39	1	5	\N	1 café offert	\N	2026-11-28 10:28:45	2026-11-28 10:28:45	t	\N
\.


--
-- Data for Name: loyalty_programs; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.loyalty_programs (id, restaurant_id, name, type, is_active, config, created_at, updated_at, loops) FROM stdin;
3	3	P	stamps	t	{"goal":10,"birthday_reward":{"enabled":true}}	2026-08-29 17:03:51	2026-08-29 17:03:51	t
5	5	Medard	spend	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#DC2626","color_secondary":"#9C1919","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":100,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-08-31 19:24:03	2026-08-31 19:24:03	t
6	6	TRUSTY	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-08-31 19:48:27	2026-08-31 19:48:27	t
7	7	MOIU	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#16A34A","color_secondary":"#0D602B","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"lines","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-08-31 20:07:13	2026-08-31 20:07:13	t
8	8	AZSTY	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-08-31 20:13:00	2026-08-31 20:13:00	t
9	9	moi	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-08-31 20:24:37	2026-08-31 20:24:37	t
10	10	ZERTH	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"waves","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-08-31 22:50:06	2026-08-31 22:50:06	t
13	13	Ets AKIF 🫠	cashback	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"waves","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":0.2,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":30,"cashback_tier_basis":"cumulative","birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-09-01 16:34:32	2026-09-01 16:34:32	t
18	18	nij	cashback	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":5,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":"cumulative","birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-03 18:57:05	2026-09-03 18:57:05	t
19	19	aaaa	cashback	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":5,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":"cumulative","birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-03 20:56:21	2026-09-03 20:56:21	t
20	20	ooooo	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-03 21:26:24	2026-09-03 21:26:24	t
17	17	maelys	cashback	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#6C7C1E","color_secondary":"#363E0F","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":3,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":"cumulative","birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":"parain r\\u00e9compense","description":null,"validity_days":null,"surprise":false,"referred_enabled":true,"referred_label":"filleul r\\u00e9compense","referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":true,"title":"r\\u00e9compense de bienvenue","description":null,"validity_days":null,"surprise":false}}	2026-09-03 15:38:32	2026-09-03 16:01:25	t
21	21	aaa	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-03 21:33:47	2026-09-03 21:33:47	t
22	22	REDT	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-05 14:38:53	2026-09-05 14:38:53	t
23	23	aaaaa	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-05 22:04:02	2026-09-05 22:04:02	t
24	25	Copa	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-05 22:05:43	2026-09-05 22:05:43	t
25	24	bbbb	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-08 09:34:28	2026-09-08 09:34:28	t
26	26	aaaagg	spend	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":100,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-08 09:44:44	2026-09-08 09:44:44	t
27	27	wuzShop	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#16A34A","color_secondary":"#0D602B","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"diamond_rounded","card_decoration_pattern":"waves","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-09-08 20:36:10	2026-09-08 20:36:10	t
1	1	Papiro	stamps	f	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#DB2777","color_secondary":"#9C1A54","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"local_cafe_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":"1 Burger offert"}}	2026-08-29 15:58:44	2026-09-11 16:54:45	t
11	11	Bio Hôtel	spend	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#0284C7","color_secondary":"#01527B","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":"storage\\/logos\\/ae250930-d810-4677-860f-23cf82eefb16.jpg?v=1788280085","fcfa_per_point":100,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-09-01 16:25:09	2026-09-28 16:56:18	t
4	4	MedSHOP	cashback	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"waves","card_gradient_type":"linear","logo_url":"storage\\/logos\\/b0cdbd98-ed4a-42e7-90d6-d80b207611a7.jpg?v=1788194002","fcfa_per_point":null,"cashback_percentage":10,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":"cumulative","birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-08-31 16:33:59	2026-09-28 16:56:18	t
2	2	La Belle	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#16A34A","color_secondary":"#0D602B","stamp_design_type":"emoji","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"lines","card_gradient_type":"linear","logo_url":"storage\\/logos\\/304a1ba0-5a75-4894-a111-22dca4ecbb5f.jpg?v=1788279795","fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":"1 Burger offer"}}	2026-08-29 16:00:14	2026-09-28 16:56:18	t
12	12	7Sp🌶ce	cashback	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#1C1917","color_secondary":"#000000","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":"storage\\/logos\\/9c6695c1-ca85-4b7d-a3a8-e4883241111a.jpg?v=1788280251","fcfa_per_point":null,"cashback_percentage":5,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":"cumulative","birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-09-01 16:30:54	2026-09-28 16:56:18	t
14	14	LPV	cashback	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#A97845","color_secondary":"#73512F","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"lines","card_gradient_type":"linear","logo_url":"storage\\/logos\\/186bcb3a-84db-4c5c-a3de-d382f4809875.jpg?v=1788280961","fcfa_per_point":null,"cashback_percentage":1,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":"cumulative","birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-09-01 16:42:46	2026-09-28 16:56:18	t
15	15	LOTUS spa 🧘‍♀️	spend	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#EA580C","color_secondary":"#A13D08","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":"storage\\/logos\\/03d69db1-ddb7-4124-8234-731329d6d901.jpg?v=1788281363","fcfa_per_point":100,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-09-01 16:49:36	2026-09-28 16:56:18	t
16	16	MASH DY	spend	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"lines","card_gradient_type":"linear","logo_url":"storage\\/logos\\/7fa6974b-f3e6-4129-a187-11e50b1ea44a.jpg?v=1788361755","fcfa_per_point":100,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null}}	2026-09-02 15:10:28	2026-09-28 16:56:18	t
29	37	wwwww	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#16A34A","color_secondary":"#0D602B","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/69db9f4e-c3ef-45db-9eea-a8101740df04.jpg?v=1790869267","fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-10-01 15:41:15	2026-10-01 15:41:15	t
30	38	aaaağ	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#DC2626","color_secondary":"#9C1919","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-10-01 17:41:05	2026-10-01 17:41:05	t
31	44	Afriklub	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#0284C7","color_secondary":"#01527B","stamp_design_type":"icon","stamp_emoji":"\\ud83c\\udfc6","stamp_icon":"emoji_emotions_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-26 12:40:22	2026-11-26 12:40:22	t
32	45	Hélène tresse	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#DC2626","color_secondary":"#9C1919","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"star_rounded","card_decoration_pattern":"waves","card_gradient_type":"linear","logo_url":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/29c067c1-c27b-4d7e-a555-fdb4b8349660.jpg?v=1795718365","fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-26 18:41:06	2026-11-26 18:41:06	t
28	28	Bamboo	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#1C1917","color_secondary":"#000000","stamp_design_type":"emoji","stamp_emoji":"\\ud83c\\udfc6","stamp_icon":"check_rounded","card_decoration_pattern":"lines","card_gradient_type":"linear","logo_url":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1790202216","fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":true,"title":"Boisson offert","description":"R\\u00e9cup\\u00e9ration dans les 2 jours suivants","validity_days":5,"surprise":false}}	2026-09-23 22:27:13	2026-11-26 19:32:29	t
33	29	aaqqmmm	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"none","card_gradient_type":"linear","logo_url":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-26 19:50:47	2026-11-26 19:50:47	t
34	46	MedRest	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#0284C7","color_secondary":"#01527B","stamp_design_type":"emoji","stamp_emoji":"\\ud83c\\udf55","stamp_icon":"check_rounded","card_decoration_pattern":"waves","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-26 22:56:02	2026-11-26 22:56:02	t
35	47	MedShop	cashback	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#4F46E5","color_secondary":"#251BC3","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":15,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":311,"cashback_tier_basis":"cumulative","birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-26 23:35:11	2026-11-26 23:35:11	t
36	48	xxxxxxxxx	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#1C1917","color_secondary":"#000000","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"waves","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-27 10:52:45	2026-11-27 10:52:45	t
37	49	MedShooop	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#DB2777","color_secondary":"#9C1A54","stamp_design_type":"emoji","stamp_emoji":"\\u2b50","stamp_icon":"local_cafe_rounded","card_decoration_pattern":"dots","card_gradient_type":"linear","logo_url":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/ee5effd3-0b4d-41e1-b766-f2d25208de68.jpg?v=1795823141","fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-27 23:47:33	2026-11-27 23:47:33	t
38	50	Boozz 👾	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#EA580C","color_secondary":"#A13D08","stamp_design_type":"emoji","stamp_emoji":"\\u2b50","stamp_icon":"check_rounded","card_decoration_pattern":"lines","card_gradient_type":"linear","logo_url":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-27 23:47:43	2026-11-27 23:47:43	t
39	51	nnnnn’	stamps	t	{"reward_validity_days":null,"show_review_button":false,"google_review_url":null,"color_primary":"#16A34A","color_secondary":"#0D602B","stamp_design_type":"icon","stamp_emoji":"\\u2728","stamp_icon":"check_rounded","card_decoration_pattern":"lines","card_gradient_type":"linear","logo_url":null,"fcfa_per_point":null,"cashback_percentage":null,"cashback_redeem_threshold_fcfa":null,"cashback_expiry_days":null,"cashback_tier_basis":null,"birthday_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false},"referral_reward":{"enabled":true,"label":null,"description":null,"validity_days":null,"surprise":false,"referred_enabled":false,"referred_label":null,"referred_description":null,"referred_validity_days":null,"referred_surprise":false},"welcome_reward":{"enabled":false,"title":null,"description":null,"validity_days":null,"surprise":false}}	2026-11-28 10:28:45	2026-11-28 10:28:45	t
\.


--
-- Data for Name: loyalty_rewards; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.loyalty_rewards (id, loyalty_card_id, restaurant_id, title, status, redeem_token, unlocked_at, expires_at, used_at, used_by_staff_user_id, canceled_at, canceled_by_staff_user_id, cancel_reason, created_at, updated_at, program_tier_id, loyalty_transaction_id, source, is_surprise) FROM stdin;
1	1	1	1 Burger offert	available	R0U6JIPNQ4MW	2026-08-29 16:06:41	\N	\N	\N	\N	\N	\N	2026-08-29 16:06:41	2026-08-29 16:06:41	\N	\N	referral	f
2	5	3	Joyeux anniversaire 🎂	available	JMY8BI23FRD6	2026-08-29 17:03:51	\N	\N	\N	\N	\N	\N	2026-08-29 17:03:51	2026-08-29 17:03:51	\N	\N	birthday	f
3	1	1	1 café offert	used	ECWTPYT6A6EU	2026-08-31 23:25:30	\N	2026-08-31 23:26:13	\N	\N	\N	\N	2026-08-31 23:25:30	2026-08-31 23:26:13	1	11	tier	f
4	1	1	1 café offert	available	PTOREIKP5D6R	2026-08-31 23:29:04	\N	\N	\N	\N	\N	\N	2026-08-31 23:29:04	2026-08-31 23:29:04	1	22	tier	f
6	11	14	1 Parfum gratuit	available	EUPILP1BIZBJ	2026-09-01 16:45:37	2026-09-11 16:45:37	\N	\N	\N	\N	\N	2026-09-01 16:45:37	2026-09-01 16:45:37	19	\N	tier	f
7	12	15	Bon d'achat de 2 000 FCFA	available	013N6AFCNBQZ	2026-09-01 16:49:50	\N	\N	\N	\N	\N	\N	2026-09-01 16:49:50	2026-09-01 16:49:50	22	48	tier	f
8	12	15	Bon d'achat de 2 000 FCFA	used	IHMLUON4AGEC	2026-09-01 16:52:28	\N	2026-09-01 16:53:41	\N	\N	\N	\N	2026-09-01 16:52:28	2026-09-01 16:53:41	22	50	tier	f
9	12	15	1 café offert	used	BZYO1VYS66NC	2026-09-01 16:52:28	\N	2026-09-01 16:53:51	\N	\N	\N	\N	2026-09-01 16:52:28	2026-09-01 16:53:51	23	50	tier	f
10	12	15	1 Dessert Gratuit	used	3TPQQMAOBTRA	2026-09-01 16:52:28	\N	2026-09-01 16:54:01	\N	\N	\N	\N	2026-09-01 16:52:28	2026-09-01 16:54:01	24	50	tier	f
5	8	11	Bon d'achat de 2 000 FCFA	canceled	YO4DSTPBGQSI	2026-09-01 16:28:39	\N	\N	\N	2026-09-02 05:01:52	\N	Tampon retiré par le marchand	2026-09-01 16:28:39	2026-09-02 05:01:52	9	40	tier	f
11	6	1	1 café offert	available	IFYUWMFBNR5J	2026-09-02 22:27:56	\N	\N	\N	\N	\N	\N	2026-09-02 22:27:56	2026-09-02 22:27:56	1	58	tier	f
12	15	17	aaaazz	used	BWSW8XULHC0O	2026-09-03 15:47:25	\N	2026-09-03 15:48:31	\N	\N	\N	\N	2026-09-03 15:47:25	2026-09-03 15:48:31	\N	\N	referral	f
13	17	17	filleul récompense	available	P3GUVGZDJUHL	2026-09-03 16:04:55	\N	\N	\N	\N	\N	\N	2026-09-03 16:04:55	2026-09-03 16:04:55	\N	\N	referral_bonus	f
14	17	17	récompense de bienvenue	available	SCIETRAXUA6W	2026-09-03 16:04:55	\N	\N	\N	\N	\N	\N	2026-09-03 16:04:55	2026-09-03 16:04:55	\N	\N	welcome	f
15	18	17	filleul récompense	available	QGKLUNBWKOK0	2026-09-03 16:07:27	\N	\N	\N	\N	\N	\N	2026-09-03 16:07:27	2026-09-03 16:07:27	\N	\N	referral_bonus	f
16	18	17	récompense de bienvenue	available	CH7PBWZ41YMR	2026-09-03 16:07:27	\N	\N	\N	\N	\N	\N	2026-09-03 16:07:27	2026-09-03 16:07:27	\N	\N	welcome	f
17	19	17	filleul récompense	available	PCLSHMBLDBWU	2026-09-03 16:13:27	\N	\N	\N	\N	\N	\N	2026-09-03 16:13:27	2026-09-03 16:13:27	\N	\N	referral_bonus	f
18	19	17	récompense de bienvenue	available	MJ7UDHLLFW31	2026-09-03 16:13:27	\N	\N	\N	\N	\N	\N	2026-09-03 16:13:27	2026-09-03 16:13:27	\N	\N	welcome	f
19	20	17	filleul récompense	available	KXG4KAOGVVCH	2026-09-03 16:15:14	\N	\N	\N	\N	\N	\N	2026-09-03 16:15:14	2026-09-03 16:15:14	\N	\N	referral_bonus	f
20	20	17	récompense de bienvenue	available	HEV3JUNTGG5Q	2026-09-03 16:15:14	\N	\N	\N	\N	\N	\N	2026-09-03 16:15:14	2026-09-03 16:15:14	\N	\N	welcome	f
21	23	28	Boisson offert	available	0TSUJLM7WRKM	2026-10-02 05:24:45	2026-10-07 05:24:45	\N	\N	\N	\N	\N	2026-10-23 07:24:45	2026-10-23 07:24:45	\N	\N	welcome	f
22	24	28	Boisson offert	used	RTVHFQWAYQ7N	2026-09-24 23:24:46	2026-09-29 23:24:46	2026-09-26 23:24:46	\N	\N	\N	\N	2026-10-23 07:24:46	2026-10-23 07:24:46	\N	\N	welcome	f
23	24	28	1 café offert	available	LGXLX6AXNCH0	2026-10-23 06:16:46	2026-11-22 07:24:46	\N	\N	\N	\N	\N	2026-10-23 07:24:46	2026-10-23 07:24:46	36	\N	tier	f
24	25	28	Boisson offert	used	QWFGGZO27IJG	2026-09-13 01:24:46	2026-09-18 01:24:46	2026-09-15 01:24:46	\N	\N	\N	\N	2026-10-23 07:24:46	2026-10-23 07:24:46	\N	\N	welcome	f
25	25	28	1 café offert	used	ZZXSW0QO4ZIF	2026-09-26 07:24:46	\N	2026-09-28 07:24:46	\N	\N	\N	\N	2026-10-23 07:24:46	2026-10-23 07:24:46	36	\N	tier	f
26	26	28	Boisson offert	available	2GNPUJLXNTZB	2026-10-08 02:24:47	2026-10-13 02:24:47	\N	\N	\N	\N	\N	2026-10-23 07:24:47	2026-10-23 07:24:47	\N	\N	welcome	f
27	27	28	Boisson offert	available	FFMQCGKRE0AM	2026-10-13 04:24:48	2026-10-18 04:24:48	\N	\N	\N	\N	\N	2026-10-23 07:24:48	2026-10-23 07:24:48	\N	\N	welcome	f
28	28	28	Boisson offert	available	SJH6TZ42GZKK	2026-10-22 04:24:49	2026-10-27 04:24:49	\N	\N	\N	\N	\N	2026-10-23 07:24:49	2026-10-23 07:24:49	\N	\N	welcome	f
29	29	28	Boisson offert	available	PFIEUBVRD6NB	2026-10-22 07:24:49	2026-10-27 07:24:49	\N	\N	\N	\N	\N	2026-10-23 07:24:49	2026-10-23 07:24:49	\N	\N	welcome	f
30	30	28	Boisson offert	available	KETRUMVOEJP3	2026-09-02 23:24:49	2026-09-07 23:24:49	\N	\N	\N	\N	\N	2026-10-23 07:24:49	2026-10-23 07:24:49	\N	\N	welcome	f
31	31	28	Boisson offert	available	F15ONDJIVGZC	2026-10-04 23:24:50	2026-10-09 23:24:50	\N	\N	\N	\N	\N	2026-10-23 07:24:50	2026-10-23 07:24:50	\N	\N	welcome	f
32	32	28	Boisson offert	available	KKEY9OKHADC8	2026-10-07 01:24:50	2026-10-12 01:24:50	\N	\N	\N	\N	\N	2026-10-23 07:24:50	2026-10-23 07:24:50	\N	\N	welcome	f
33	33	28	Boisson offert	available	GZ5GB12F7QUU	2026-10-09 00:24:51	2026-10-14 00:24:51	\N	\N	\N	\N	\N	2026-10-23 07:24:51	2026-10-23 07:24:51	\N	\N	welcome	f
34	34	28	Boisson offert	used	K6OMU7KA0NAE	2026-08-24 01:24:51	2026-08-29 01:24:51	2026-08-27 01:24:51	\N	\N	\N	\N	2026-10-23 07:24:51	2026-10-23 07:24:51	\N	\N	welcome	f
35	34	28	1 café offert	used	YQKUWJUHXIWZ	2026-09-30 07:24:51	\N	2026-10-03 07:24:51	\N	\N	\N	\N	2026-10-23 07:24:51	2026-10-23 07:24:51	36	\N	tier	f
36	34	28	1 café offert	used	09VRFRTFOAYJ	2026-10-08 07:24:51	\N	2026-10-13 07:24:51	\N	\N	\N	\N	2026-10-23 07:24:51	2026-10-23 07:24:51	36	\N	tier	f
37	36	28	Boisson offert	available	HRNG9YMAGTFQ	2026-11-26 11:18:42	2026-12-01 11:18:42	\N	\N	\N	\N	\N	2026-11-26 11:18:42	2026-11-26 11:18:42	\N	\N	welcome	f
38	38	28	Boisson offert	available	BFHSMLXPWO9A	2026-11-26 13:15:38	2026-12-01 13:15:38	\N	\N	\N	\N	\N	2026-11-26 13:15:38	2026-11-26 13:15:38	\N	\N	welcome	f
39	39	28	Boisson offert	used	NEWFFAAFQ6YR	2026-11-26 15:47:42	2026-12-01 15:47:42	2026-11-26 15:57:50	\N	\N	\N	\N	2026-11-26 15:47:42	2026-11-26 15:57:50	\N	\N	welcome	f
40	51	51	1 café offert	available	JNPB4EWS3GGO	2026-11-28 11:40:19	\N	\N	\N	\N	\N	\N	2026-11-28 11:40:19	2026-11-28 11:40:19	46	178	tier	f
41	52	28	Boisson offert	available	IZJFH1G3K0TE	2026-11-28 12:19:36	2026-12-03 12:19:36	\N	\N	\N	\N	\N	2026-11-28 12:19:36	2026-11-28 12:19:36	\N	\N	welcome	f
\.


--
-- Data for Name: loyalty_transactions; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.loyalty_transactions (id, loyalty_card_id, staff_user_id, type, value, montant_commande_fcfa, validation_method, status, canceled_by_staff_user_id, canceled_at, meta, created_at, updated_at, is_suspicious, suspicious_reason) FROM stdin;
1	4	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-08-29 16:06:41	2026-08-29 16:06:41	f	\N
2	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-08-29 18:47:22	2026-08-29 18:47:22	f	\N
3	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-08-29 19:44:23	2026-08-29 19:44:23	f	\N
4	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-08-31 23:17:56	2026-08-31 23:17:56	f	\N
5	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-08-31 23:25:05	2026-08-31 23:25:05	f	\N
6	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-08-31 23:25:09	2026-08-31 23:25:09	f	\N
7	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-08-31 23:25:12	2026-08-31 23:25:12	f	\N
8	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-08-31 23:25:17	2026-08-31 23:25:17	f	\N
9	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-08-31 23:25:20	2026-08-31 23:25:20	f	\N
10	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":8,"after":9,"cycles":0}	2026-08-31 23:25:25	2026-08-31 23:25:25	f	\N
11	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":9,"after":0,"cycles":1}	2026-08-31 23:25:30	2026-08-31 23:25:30	f	\N
12	1	\N	cycle_completed	10.00	\N	merchant_app	valid	\N	\N	\N	2026-08-31 23:25:30	2026-08-31 23:25:30	f	\N
13	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-08-31 23:26:54	2026-08-31 23:26:54	f	\N
14	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-08-31 23:27:11	2026-08-31 23:27:11	f	\N
15	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-08-31 23:28:31	2026-08-31 23:28:31	f	\N
16	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-08-31 23:28:36	2026-08-31 23:28:36	f	\N
17	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-08-31 23:28:40	2026-08-31 23:28:40	f	\N
18	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-08-31 23:28:43	2026-08-31 23:28:43	f	\N
19	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-08-31 23:28:47	2026-08-31 23:28:47	f	\N
20	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-08-31 23:28:50	2026-08-31 23:28:50	f	\N
21	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":8,"after":9,"cycles":0}	2026-08-31 23:28:53	2026-08-31 23:28:53	f	\N
22	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":9,"after":0,"cycles":1}	2026-08-31 23:29:04	2026-08-31 23:29:04	f	\N
23	1	\N	cycle_completed	10.00	\N	merchant_app	valid	\N	\N	\N	2026-08-31 23:29:04	2026-08-31 23:29:04	f	\N
24	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-08-31 23:30:29	2026-08-31 23:30:29	f	\N
25	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-08-31 23:30:33	2026-08-31 23:30:33	f	\N
26	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-08-31 23:30:37	2026-08-31 23:30:37	f	\N
27	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-08-31 23:30:42	2026-08-31 23:30:42	f	\N
28	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-09-01 00:00:40	2026-09-01 00:00:40	f	\N
29	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-09-01 00:00:44	2026-09-01 00:00:44	f	\N
30	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-09-01 00:01:07	2026-09-01 00:01:07	f	\N
31	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-09-01 00:01:11	2026-09-01 00:01:11	f	\N
32	1	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":8,"after":9,"cycles":0}	2026-09-01 00:01:15	2026-09-01 00:01:15	f	\N
33	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-01 16:21:25	2026-09-01 16:21:25	f	\N
34	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-09-01 16:21:30	2026-09-01 16:21:30	f	\N
35	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-09-01 16:21:34	2026-09-01 16:21:34	f	\N
36	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-09-01 16:21:42	2026-09-01 16:21:42	f	\N
37	7	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-01 16:22:29	2026-09-01 16:22:29	f	\N
38	7	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-09-01 16:22:35	2026-09-01 16:22:35	f	\N
39	7	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-09-01 16:22:40	2026-09-01 16:22:40	f	\N
40	8	\N	stamp	100.00	10000.00	merchant_app	valid	\N	\N	{"before":0,"after":100,"cycles":0}	2026-09-01 16:28:39	2026-09-01 16:28:39	f	\N
41	8	\N	stamp	50.00	5000.00	merchant_app	valid	\N	\N	{"before":100,"after":150,"cycles":0}	2026-09-01 16:29:03	2026-09-01 16:29:03	f	\N
42	9	\N	cashback_earn	1500.00	30000.00	merchant_app	valid	\N	\N	\N	2026-09-01 16:31:39	2026-09-01 16:31:39	f	\N
43	9	\N	cashback_redeem	1250.00	20000.00	merchant_app	valid	\N	\N	\N	2026-09-01 16:32:07	2026-09-01 16:32:07	f	\N
44	9	\N	cashback_earn	877.50	17550.00	merchant_app	valid	\N	\N	\N	2026-09-01 16:32:23	2026-09-01 16:32:23	f	\N
45	10	\N	cashback_earn	400.00	200000.00	merchant_app	valid	\N	\N	\N	2026-09-01 16:39:30	2026-09-01 16:39:30	f	\N
46	10	\N	cashback_earn	400.00	200000.00	merchant_app	valid	\N	\N	\N	2026-09-01 16:39:51	2026-09-01 16:39:51	f	\N
47	11	\N	cashback_earn	1000.00	100000.00	merchant_app	valid	\N	\N	\N	2026-09-01 16:45:37	2026-09-01 16:45:37	f	\N
48	12	\N	stamp	100.00	10000.00	merchant_app	valid	\N	\N	{"before":0,"after":0,"cycles":1}	2026-09-01 16:49:50	2026-09-01 16:49:50	f	\N
49	12	\N	cycle_completed	100.00	\N	merchant_app	valid	\N	\N	\N	2026-09-01 16:49:50	2026-09-01 16:49:50	f	\N
50	12	\N	stamp	1100.00	110000.00	merchant_app	valid	\N	\N	{"before":0,"after":1100,"cycles":0}	2026-09-01 16:52:28	2026-09-01 16:52:28	f	\N
51	8	\N	stamp_reversal	-50.00	\N	merchant_app	valid	\N	\N	{"reverses_transaction_id":41}	2026-09-02 04:53:09	2026-09-02 04:53:09	f	\N
52	8	\N	stamp_reversal	-100.00	\N	merchant_app	valid	\N	\N	{"reverses_transaction_id":40}	2026-09-02 05:01:52	2026-09-02 05:01:52	f	\N
53	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-09-02 22:21:29	2026-09-02 22:21:29	f	\N
54	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-09-02 22:26:44	2026-09-02 22:26:44	f	\N
55	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-09-02 22:27:00	2026-09-02 22:27:00	f	\N
56	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-09-02 22:27:24	2026-09-02 22:27:24	f	\N
57	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":8,"after":9,"cycles":0}	2026-09-02 22:27:45	2026-09-02 22:27:45	f	\N
58	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":9,"after":0,"cycles":1}	2026-09-02 22:27:56	2026-09-02 22:27:56	f	\N
59	6	\N	cycle_completed	10.00	\N	merchant_app	valid	\N	\N	\N	2026-09-02 22:27:56	2026-09-02 22:27:56	f	\N
60	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-03 01:09:01	2026-09-03 01:09:01	f	\N
61	14	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-03 10:41:24	2026-09-03 10:41:24	f	\N
62	14	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-09-03 10:41:42	2026-09-03 10:41:42	f	\N
63	14	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-09-03 10:41:53	2026-09-03 10:41:53	f	\N
64	16	\N	cashback_earn	900.00	30000.00	merchant_app	valid	\N	\N	{"before":0,"after":900}	2026-09-03 15:47:25	2026-09-03 15:47:25	f	\N
65	14	\N	stamp_reversal	-1.00	\N	merchant_app	valid	\N	\N	{"reverses_transaction_id":63}	2026-09-03 22:13:20	2026-09-03 22:13:20	f	\N
66	14	\N	stamp_reversal	-1.00	\N	merchant_app	valid	\N	\N	{"reverses_transaction_id":62}	2026-09-10 17:13:50	2026-09-10 17:13:50	f	\N
67	21	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-24 21:42:54	2026-09-24 21:42:54	f	\N
68	21	\N	stamp_reversal	-1.00	\N	merchant_app	valid	\N	\N	{"reverses_transaction_id":67}	2026-09-24 21:44:33	2026-09-24 21:44:33	f	\N
69	21	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-24 21:45:33	2026-09-24 21:45:33	f	\N
70	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-09-27 23:42:38	2026-09-27 23:42:38	f	\N
71	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-01 15:34:13	2026-10-01 15:34:13	f	\N
72	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-01 15:34:17	2026-10-01 15:34:17	f	\N
73	6	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-10-01 15:34:21	2026-10-01 15:34:21	f	\N
74	22	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-01 17:44:27	2026-10-01 17:44:27	f	\N
75	21	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-01 17:51:18	2026-10-01 17:51:18	f	\N
76	23	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-02 23:09:45	2026-10-02 23:09:45	f	\N
77	23	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-05 23:41:45	2026-10-05 23:41:45	f	\N
78	23	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-08 19:49:45	2026-10-08 19:49:45	f	\N
79	23	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-11 18:04:45	2026-10-11 18:04:45	f	\N
80	23	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-10-14 17:39:45	2026-10-14 17:39:45	f	\N
81	23	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-10-17 23:19:45	2026-10-17 23:19:45	f	\N
82	23	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-10-20 23:50:45	2026-10-20 23:50:45	f	\N
83	23	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-10-22 18:31:45	2026-10-22 18:31:45	f	\N
84	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-25 23:54:46	2026-09-25 23:54:46	f	\N
85	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-09-28 20:12:46	2026-09-28 20:12:46	f	\N
86	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-02 20:45:46	2026-10-02 20:45:46	f	\N
87	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-06 00:21:46	2026-10-06 00:21:46	f	\N
88	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-10-09 18:42:46	2026-10-09 18:42:46	f	\N
89	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-10-12 23:29:46	2026-10-12 23:29:46	f	\N
90	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-10-16 02:51:46	2026-10-16 02:51:46	f	\N
91	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-10-18 17:33:46	2026-10-18 17:33:46	f	\N
92	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":8,"after":9,"cycles":0}	2026-10-22 01:23:46	2026-10-22 01:23:46	f	\N
93	24	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":9,"after":0,"cycles":1}	2026-10-24 00:29:46	2026-10-24 00:29:46	f	\N
94	24	\N	cycle_completed	10.00	\N	merchant_app	valid	\N	\N	\N	2026-10-24 00:29:46	2026-10-24 00:29:46	f	\N
95	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-13 16:16:46	2026-09-13 16:16:46	f	\N
96	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-09-18 02:10:46	2026-09-18 02:10:46	f	\N
97	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-09-20 19:24:46	2026-09-20 19:24:46	f	\N
98	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-09-23 19:11:46	2026-09-23 19:11:46	f	\N
99	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-09-26 17:31:46	2026-09-26 17:31:46	f	\N
100	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-09-29 20:51:46	2026-09-29 20:51:46	f	\N
101	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-10-02 17:46:46	2026-10-02 17:46:46	f	\N
102	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-10-05 17:28:46	2026-10-05 17:28:46	f	\N
103	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":8,"after":9,"cycles":0}	2026-10-09 00:12:46	2026-10-09 00:12:46	f	\N
104	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":9,"after":0,"cycles":1}	2026-10-11 19:24:46	2026-10-11 19:24:46	f	\N
105	25	\N	cycle_completed	10.00	\N	merchant_app	valid	\N	\N	\N	2026-10-11 19:24:46	2026-10-11 19:24:46	f	\N
106	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-14 20:12:46	2026-10-14 20:12:46	f	\N
107	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-17 22:53:46	2026-10-17 22:53:46	f	\N
108	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-21 01:00:46	2026-10-21 01:00:46	f	\N
109	25	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-23 00:46:46	2026-10-23 00:46:46	f	\N
110	26	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-08 23:04:47	2026-10-08 23:04:47	f	\N
111	26	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-12 01:12:47	2026-10-12 01:12:47	f	\N
112	26	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-15 02:55:47	2026-10-15 02:55:47	f	\N
113	26	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-17 17:39:47	2026-10-17 17:39:47	f	\N
114	26	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-10-21 21:00:47	2026-10-21 21:00:47	f	\N
115	27	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-13 18:33:48	2026-10-13 18:33:48	f	\N
116	27	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-17 23:54:48	2026-10-17 23:54:48	f	\N
117	27	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-21 15:59:48	2026-10-21 15:59:48	f	\N
118	28	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-22 15:36:49	2026-10-22 15:36:49	f	\N
119	30	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-09-03 16:25:49	2026-09-03 16:25:49	f	\N
120	30	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-09-11 20:26:49	2026-09-11 20:26:49	f	\N
121	31	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-05 23:20:50	2026-10-05 23:20:50	f	\N
122	31	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-08 19:36:50	2026-10-08 19:36:50	f	\N
123	31	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-11 16:17:50	2026-10-11 16:17:50	f	\N
124	31	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-13 21:06:50	2026-10-13 21:06:50	f	\N
125	31	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-10-16 17:48:50	2026-10-16 17:48:50	f	\N
126	31	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-10-19 19:10:50	2026-10-19 19:10:50	f	\N
127	31	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-10-24 00:56:50	2026-10-24 00:56:50	f	\N
128	32	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-08 00:59:50	2026-10-08 00:59:50	f	\N
129	32	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-10 17:41:50	2026-10-10 17:41:50	f	\N
130	32	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-14 01:55:50	2026-10-14 01:55:50	f	\N
131	32	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-16 16:18:50	2026-10-16 16:18:50	f	\N
132	32	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-10-19 18:26:50	2026-10-19 18:26:50	f	\N
133	32	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-10-22 22:11:50	2026-10-22 22:11:50	f	\N
134	33	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-10 02:15:51	2026-10-10 02:15:51	f	\N
135	33	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-13 23:32:51	2026-10-13 23:32:51	f	\N
136	33	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-18 15:54:51	2026-10-18 15:54:51	f	\N
137	33	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-22 00:55:51	2026-10-22 00:55:51	f	\N
138	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-08-25 00:04:51	2026-08-25 00:04:51	f	\N
139	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-08-28 17:18:51	2026-08-28 17:18:51	f	\N
140	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-09-02 03:11:51	2026-09-02 03:11:51	f	\N
141	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-09-05 15:45:51	2026-09-05 15:45:51	f	\N
142	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-09-10 02:08:51	2026-09-10 02:08:51	f	\N
143	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-09-14 00:15:51	2026-09-14 00:15:51	f	\N
144	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-09-18 00:54:51	2026-09-18 00:54:51	f	\N
145	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-09-22 02:58:51	2026-09-22 02:58:51	f	\N
146	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":8,"after":9,"cycles":0}	2026-09-26 02:58:51	2026-09-26 02:58:51	f	\N
147	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":9,"after":0,"cycles":1}	2026-09-29 00:20:51	2026-09-29 00:20:51	f	\N
148	34	\N	cycle_completed	10.00	\N	merchant_app	valid	\N	\N	\N	2026-09-29 00:20:51	2026-09-29 00:20:51	f	\N
149	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-01 20:31:51	2026-10-01 20:31:51	f	\N
150	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-04 23:48:51	2026-10-04 23:48:51	f	\N
151	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-10-07 19:30:51	2026-10-07 19:30:51	f	\N
152	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-10-10 17:40:51	2026-10-10 17:40:51	f	\N
153	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":5,"cycles":0}	2026-10-14 00:52:51	2026-10-14 00:52:51	f	\N
154	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":5,"after":6,"cycles":0}	2026-10-17 02:14:51	2026-10-17 02:14:51	f	\N
155	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":6,"after":7,"cycles":0}	2026-10-18 21:05:51	2026-10-18 21:05:51	f	\N
156	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":7,"after":8,"cycles":0}	2026-10-21 02:14:51	2026-10-21 02:14:51	f	\N
157	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":8,"after":9,"cycles":0}	2026-10-21 18:50:51	2026-10-21 18:50:51	f	\N
158	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":9,"after":0,"cycles":1}	2026-10-22 21:02:51	2026-10-22 21:02:51	f	\N
159	34	\N	cycle_completed	10.00	\N	merchant_app	valid	\N	\N	\N	2026-10-22 21:02:51	2026-10-22 21:02:51	f	\N
160	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-10-23 17:33:51	2026-10-23 17:33:51	f	\N
161	34	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-10-24 02:32:51	2026-10-24 02:32:51	f	\N
162	35	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-11-26 11:32:14	2026-11-26 11:32:14	f	\N
163	35	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-11-26 11:32:32	2026-11-26 11:32:32	f	\N
164	37	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-11-26 12:53:55	2026-11-26 12:53:55	f	\N
165	37	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-11-26 12:54:01	2026-11-26 12:54:01	f	\N
166	37	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-11-26 12:54:15	2026-11-26 12:54:15	f	\N
167	38	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-11-26 13:16:28	2026-11-26 13:16:28	f	\N
168	38	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-11-26 13:16:32	2026-11-26 13:16:32	f	\N
169	40	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-11-26 18:46:13	2026-11-26 18:46:13	f	\N
170	41	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-11-26 19:52:23	2026-11-26 19:52:23	f	\N
171	41	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-11-26 19:52:28	2026-11-26 19:52:28	f	\N
172	41	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-11-26 19:52:34	2026-11-26 19:52:34	f	\N
173	43	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-11-26 22:57:53	2026-11-26 22:57:53	f	\N
174	51	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":0,"after":1,"cycles":0}	2026-11-28 10:30:15	2026-11-28 10:30:15	f	\N
175	51	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":1,"after":2,"cycles":0}	2026-11-28 10:31:59	2026-11-28 10:31:59	f	\N
176	51	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":2,"after":3,"cycles":0}	2026-11-28 10:32:20	2026-11-28 10:32:20	f	\N
177	51	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":3,"after":4,"cycles":0}	2026-11-28 11:40:14	2026-11-28 11:40:14	f	\N
178	51	\N	stamp	1.00	\N	merchant_app	valid	\N	\N	{"before":4,"after":0,"cycles":1}	2026-11-28 11:40:18	2026-11-28 11:40:18	f	\N
179	51	\N	cycle_completed	5.00	\N	merchant_app	valid	\N	\N	\N	2026-11-28 11:40:19	2026-11-28 11:40:19	f	\N
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.migrations (id, migration, batch) FROM stdin;
1	0001_01_01_000000_create_users_table	1
2	0001_01_01_000001_create_cache_table	1
3	0001_01_01_000002_create_jobs_table	1
4	2026_06_17_213309_create_device_tokens_table	1
5	2026_06_17_213555_create_personal_access_tokens_table	1
6	2026_06_18_025100_add_birthday_to_users_table	1
7	2026_06_19_003028_add_loyalty_points_to_users_table	1
8	2026_06_28_224324_create_rewards_table	1
9	2026_06_29_132319_create_reward_notification_logs_table	1
10	2026_07_20_000001_create_plans_table	1
11	2026_07_20_000002_create_restaurants_table	1
12	2026_07_20_000003_create_subscriptions_table	1
13	2026_07_20_000004_create_staff_users_table	1
14	2026_07_20_000005_create_clients_table	1
15	2026_07_20_000006_create_super_admins_table	1
16	2026_07_20_000007_create_loyalty_programs_table	1
17	2026_07_20_000008_create_loyalty_cards_table	1
18	2026_07_20_000009_create_loyalty_transactions_table	1
19	2026_07_20_000010_create_notification_campaigns_table	1
20	2026_07_20_000011_create_notification_logs_table	1
21	2026_07_20_000012_create_client_restaurant_geo_optins_table	1
22	2026_07_20_000013_create_referrals_table	1
23	2026_07_20_000014_create_restaurant_affinities_table	1
24	2026_07_20_000015_create_action_logs_table	1
25	2026_07_20_000016_create_payment_transactions_table	1
26	2026_07_20_234013_create_permission_tables	1
27	2026_08_15_203022_add_auth_fields_to_restaurants_table	1
28	2026_08_15_205646_add_oauth_fields_to_restaurants_table	1
29	2026_08_16_095512_add_sms_credits_to_restaurants_table	1
30	2026_08_16_120000_add_country_to_restaurants_table	1
31	2026_08_16_130000_add_short_code_to_restaurants_table	1
32	2026_08_18_000000_add_unique_restaurant_id_to_loyalty_programs_table	1
33	2026_08_20_005051_create_loyalty_rewards_table	1
34	2026_08_20_013236_migrate_points_loyalty_programs_to_stamps	1
35	2026_08_21_100000_create_loyalty_program_tiers_table	1
36	2026_08_21_100001_add_program_tier_id_to_loyalty_rewards_table	1
37	2026_08_21_110000_add_reveal_reward_to_loyalty_program_tiers_table	1
38	2026_08_21_120000_add_notification_preferences_to_restaurants_table	1
39	2026_08_21_130000_constrain_staff_users_role	1
40	2026_08_21_200000_run_loyalty_tier_migration	1
41	2026_08_21_210000_add_loops_to_loyalty_programs_table	1
42	2026_08_21_210001_add_completion_and_max_level_to_loyalty_cards_table	1
43	2026_08_24_000001_add_loyalty_transaction_id_to_loyalty_rewards_table	1
44	2026_08_26_000001_add_opening_hours_to_restaurants_table	1
45	2026_08_26_000002_add_soft_deletes_to_restaurants_table	1
46	2026_08_26_000003_add_cycles_completed_to_loyalty_cards_table	1
47	2026_08_26_150000_add_icon_key_to_loyalty_program_tiers_table	1
48	2026_08_26_150001_run_rename_canonical_loyalty_tiers	1
49	2026_08_28_053000_make_reward_description_nullable_on_loyalty_program_tiers	1
50	2026_08_28_152951_make_device_tokens_polymorphic	1
51	2026_08_28_160000_add_source_to_loyalty_rewards_table	1
52	2026_08_29_090000_add_is_surprise_to_loyalty_rewards_table	1
53	2026_08_29_100000_add_referral_columns_to_loyalty_cards_table	1
54	2026_08_29_100001_replace_referrals_table_for_qr_referral_system	1
55	2026_08_29_100002_drop_signup_referral_columns_from_clients_table	1
56	2026_08_29_190000_create_notifications_table	2
57	2026_08_29_205530_add_archived_at_to_notification_campaigns_table	3
58	2026_09_02_210000_add_image_url_to_notification_campaigns_table	4
59	2026_09_02_061534_add_type_to_notification_campaigns_table	5
60	2026_09_02_220846_create_reviews_table	6
61	2026_09_03_015746_add_fraud_columns_to_loyalty_transactions_table	7
62	2026_09_03_150000_add_referred_reward_to_referrals_table	8
63	0000_00_00_000000_enable_postgis_extension	9
64	2026_09_22_000001_add_proximity_settings_to_restaurants_table	10
65	2026_09_22_000002_add_tracking_fields_to_client_restaurant_geo_optins_table	10
66	2026_09_27_011536_create_advertisements_table	11
67	2026_09_28_000001_add_social_profiles_to_restaurants_table	12
68	2026_09_29_000001_add_fcm_suspension_to_restaurants_table	13
69	2026_11_26_163500_allow_web_platform_in_device_tokens_table	14
\.


--
-- Data for Name: model_has_permissions; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.model_has_permissions (permission_id, model_type, model_id) FROM stdin;
\.


--
-- Data for Name: model_has_roles; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.model_has_roles (role_id, model_type, model_id) FROM stdin;
\.


--
-- Data for Name: notification_campaigns; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.notification_campaigns (id, restaurant_id, title, message, kind, trigger_type, target, scheduled_at, sent_at, status, created_at, updated_at, archived_at, image_url, type) FROM stdin;
1	1	Campagne SMS	Promotion	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[1]}	\N	2026-08-29 18:39:41	sent	2026-08-29 18:39:41	2026-08-29 18:39:41	\N	\N	promotion
2	1	Campagne SMS	promoooooooo	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[2]}	\N	2026-08-29 18:40:16	sent	2026-08-29 18:40:16	2026-08-29 18:40:16	\N	\N	promotion
3	1	Campagne SMS	aaaa	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[2,1]}	\N	2026-08-29 18:47:47	sent	2026-08-29 18:47:47	2026-08-29 18:47:47	\N	\N	promotion
4	1	Campagne SMS	eeeerr	manual	\N	{"recipient_type":"manual","recipients_count":2,"recipient_client_ids":[2,1]}	\N	2026-08-29 19:05:10	sent	2026-08-29 19:05:10	2026-08-29 19:05:10	\N	\N	promotion
5	1	Campagne SMS	uwjwjhdu	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[2,1]}	\N	2026-08-29 19:44:10	sent	2026-08-29 19:44:10	2026-08-29 19:44:10	\N	\N	promotion
6	1	Campagne SMS	Aaaaaa	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[2]}	\N	2026-08-29 19:44:59	sent	2026-08-29 19:44:59	2026-08-29 19:44:59	\N	\N	promotion
7	1	Campagne SMS	Bbbbbb	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[1]}	\N	2026-08-29 19:45:20	sent	2026-08-29 19:45:20	2026-08-29 19:45:20	\N	\N	promotion
8	1	Campagne SMS	oooo	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[2,1]}	\N	2026-08-29 19:55:17	sent	2026-08-29 19:55:17	2026-08-29 19:55:17	\N	\N	promotion
13	1	Campagne SMS	programmé	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[2,1]}	2026-09-01 00:03:00	2026-09-03 00:49:25	sent	2026-09-01 00:02:19	2026-09-03 00:49:25	\N	\N	promotion
10	1	Campagne SMS	ezzz	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[2,1]}	\N	2026-08-29 23:52:57	sent	2026-08-29 23:52:57	2026-08-29 23:52:57	\N	\N	promotion
11	1	Campagne SMS	aaaaaa	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[2,1]}	\N	2026-08-31 23:47:53	sent	2026-08-31 23:47:53	2026-08-31 23:47:53	\N	\N	promotion
12	1	Campagne SMS	récompense proche	manual	\N	{"recipient_type":"manual","recipients_count":2,"recipient_client_ids":[2,1]}	\N	2026-09-01 00:01:43	sent	2026-09-01 00:01:43	2026-09-01 00:01:43	\N	\N	promotion
14	15	Campagne SMS	Promotion spéciale 🥳💥	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[4,6]}	\N	2026-09-01 22:48:56	sent	2026-09-01 22:48:56	2026-09-01 22:48:56	\N	\N	promotion
15	11	Campagne SMS	aaaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-02 06:11:34	sent	2026-09-02 06:11:34	2026-09-02 06:11:34	\N	\N	promotion
18	14	Votre avis compte	comment ?	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-02 07:10:23	sent	2026-09-02 07:10:23	2026-09-02 07:10:23	\N	\N	review
20	14	Plus qu'un tampon	plus proche	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-02 11:52:25	sent	2026-09-02 11:52:25	2026-09-02 11:52:25	\N	\N	progress
23	1	vous nous manquez	bbbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 12:29:35	sent	2026-09-02 12:29:35	2026-09-02 12:29:35	\N	\N	reminder
24	1	votre avis compte	aaaaa	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 12:30:00	sent	2026-09-02 12:30:00	2026-09-02 12:30:00	\N	\N	review
25	1	aaaa	bbbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 12:30:16	sent	2026-09-02 12:30:16	2026-09-02 12:30:16	\N	\N	referral
27	1	vous nous manquez	aaaa	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:35:58	sent	2026-09-02 21:35:58	2026-09-02 21:35:58	\N	\N	reminder
28	1	Votre Avis compte	votre appréciation	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:36:47	sent	2026-09-02 21:36:47	2026-09-02 21:36:47	\N	\N	review
29	1	récompense	aaaa	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:38:27	sent	2026-09-02 21:38:27	2026-09-02 21:38:27	\N	\N	reward
30	1	aaa	bbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:38:41	sent	2026-09-02 21:38:41	2026-09-02 21:38:41	\N	\N	progress
31	1	récompense	aaaa	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:39:32	sent	2026-09-02 21:39:32	2026-09-02 21:39:32	\N	\N	reward
32	1	aaaa	bbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:44:14	sent	2026-09-02 21:44:14	2026-09-02 21:44:14	\N	\N	cashback
33	1	aaa	bbbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:47:21	sent	2026-09-02 21:47:21	2026-09-02 21:47:21	\N	\N	referral
36	1	Votre avis compte 😁	Comment vous allez ?	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:55:27	sent	2026-09-02 21:55:27	2026-09-02 21:55:27	\N	\N	review
17	14	Vous nous manquez	on vous attends	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-02 07:09:13	sent	2026-09-02 07:09:13	2026-09-03 00:31:48	2026-09-03 00:31:48	\N	reminder
9	1	Campagne SMS	oooo	manual	\N	{"recipient_type":"manual","recipients_count":2,"recipient_client_ids":[2,1]}	2026-08-29 23:52:00	2026-09-03 00:49:25	sent	2026-08-29 23:19:25	2026-09-03 00:49:25	\N	\N	promotion
19	14	aaaaa	bbbbbbb	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-02 07:11:29	sent	2026-09-02 07:11:29	2026-09-28 16:56:18	\N	storage/campaigns/d83d6gjGXHVOEGzz6vLWzEvCmU3Hw7So0FqxULBf.jpg	promotion
21	14	aaaa	aaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-02 11:58:32	sent	2026-09-02 11:58:32	2026-09-28 16:56:18	\N	storage/campaigns/dVSrfvDTi6HLek5gzMfU1ORu9AcvwIEr3U9MFKWz.jpg	promotion
38	1	tev	1sbdk	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 22:20:07	sent	2026-09-02 22:20:07	2026-09-02 22:20:07	\N	\N	reward
39	1	récompense dispo	aaaa	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 22:28:42	sent	2026-09-02 22:28:42	2026-09-02 22:28:42	\N	\N	reward
41	1	aaaa	aaaa	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 22:45:46	sent	2026-09-02 22:45:46	2026-09-02 22:45:46	\N	\N	reward
42	1	aaa	bbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 23:02:08	sent	2026-09-02 23:02:08	2026-09-02 23:02:08	\N	\N	review
43	1	Récompense	aaa	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 23:05:27	sent	2026-09-02 23:05:27	2026-09-02 23:05:27	\N	\N	reward
44	1	aaa	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 23:06:02	sent	2026-09-02 23:06:02	2026-09-02 23:06:02	\N	\N	reminder
45	1	aaaa	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 23:07:33	sent	2026-09-02 23:07:33	2026-09-02 23:07:33	\N	\N	progress
46	1	aaaa	bbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 23:07:53	sent	2026-09-02 23:07:53	2026-09-02 23:07:53	\N	\N	referral
47	1	avis	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 23:18:16	sent	2026-09-02 23:18:16	2026-09-02 23:18:16	\N	\N	review
48	1	parrainage	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 23:20:43	sent	2026-09-02 23:20:43	2026-09-02 23:20:43	\N	\N	referral
49	1	récompense	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 23:21:06	sent	2026-09-02 23:21:06	2026-09-02 23:21:06	\N	\N	reward
50	1	récompense	\N	manual	\N	{"recipient_type":"reward_available","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-02 23:32:58	sent	2026-09-02 23:32:58	2026-09-02 23:32:58	\N	\N	reward
16	14	-20% sur les Burgers	profitez au max	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-02 06:58:57	sent	2026-09-02 06:58:57	2026-09-02 23:39:19	2026-09-02 23:39:19	\N	promotion
52	1	avis	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-03 00:39:13	sent	2026-09-03 00:39:13	2026-09-03 00:39:13	\N	\N	review
53	1	tampon	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	2026-09-03 00:47:00	2026-09-03 00:49:26	sent	2026-09-03 00:46:07	2026-09-03 00:49:26	\N	\N	progress
55	1	nnnn	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-03 01:04:06	sent	2026-09-03 01:04:06	2026-09-03 01:04:06	\N	\N	promotion
54	1	aaa	\N	manual	\N	{"recipient_type":"reward_available","recipients_count":1,"recipient_client_ids":[4]}	2026-09-03 00:57:00	2026-09-03 01:21:04	sent	2026-09-03 00:55:12	2026-09-03 01:21:04	\N	\N	reward
56	1	ccc	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	2026-09-03 01:06:00	2026-09-03 01:21:05	sent	2026-09-03 01:04:53	2026-09-03 01:21:05	\N	\N	promotion
57	1	aviii	\N	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[2,1,4]}	2026-09-03 01:30:00	2026-09-03 01:30:01	sent	2026-09-03 01:28:52	2026-09-03 01:30:01	\N	\N	review
61	1	aaaaa	ooooo	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	\N	draft	2026-09-03 02:17:59	2026-09-03 02:24:26	2026-09-03 02:24:26	\N	reminder
59	1			manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	\N	draft	2026-09-03 01:43:43	2026-09-03 02:24:28	2026-09-03 02:24:28	\N	review
60	1			manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	\N	draft	2026-09-03 01:43:43	2026-09-03 02:24:28	2026-09-03 02:24:28	\N	review
63	1	ggg	hyy	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[2,1,4],"draft_step":3}	\N	\N	draft	2026-09-03 02:30:13	2026-09-03 02:38:52	\N	\N	reminder
62	1	aaaa	bbbb	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[2,1,4],"draft_step":2}	\N	\N	draft	2026-09-03 02:24:11	2026-09-03 02:39:17	2026-09-03 02:24:26	\N	referral
68	1	avis	\N	manual	\N	{"recipient_type":"manual","recipients_count":4,"recipient_client_ids":[2,1,4,7]}	\N	2026-09-03 10:50:25	sent	2026-09-03 10:50:25	2026-09-03 10:50:25	\N	\N	review
66	1	Plus qu'un tampon	aaaa	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[2,1,4]}	2026-09-03 10:30:00	2026-09-03 10:30:00	sent	2026-09-03 10:27:43	2026-09-03 10:30:00	\N	\N	progress
58	1			manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	\N	draft	2026-09-03 01:40:33	2026-09-03 23:21:21	2026-09-03 23:21:21	\N	promotion
69	1	aaaa	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,4,7]}	\N	2026-09-03 10:52:59	sent	2026-09-03 10:52:59	2026-09-03 23:21:34	2026-09-03 23:21:34	\N	reminder
72	1	avis	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-03 23:29:07	sent	2026-09-03 23:29:07	2026-09-03 23:29:07	\N	\N	review
73	1	aaa	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-03 23:29:42	sent	2026-09-03 23:29:42	2026-09-03 23:29:42	\N	\N	progress
74	1	Parrainage	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-03 23:29:57	sent	2026-09-03 23:29:57	2026-09-03 23:29:57	\N	\N	referral
81	1	votre avis compte	comment vous allez aujourd'hui ?	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-09 23:22:14	sent	2026-09-09 23:22:14	2026-09-09 23:22:14	\N	\N	review
83	1	vous nous manquez	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-09 23:23:13	sent	2026-09-09 23:23:13	2026-09-11 23:04:35	2026-09-11 23:04:35	\N	reminder
86	1	frs	Venez oooh	manual	\N	{"recipient_type":"manual","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-10 17:21:29	sent	2026-09-10 17:21:29	2026-09-11 23:17:53	2026-09-11 23:17:53	\N	progress
82	1	parrainez vos amis	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-09 23:22:55	sent	2026-09-09 23:22:55	2026-09-12 00:12:08	2026-09-12 00:12:08	\N	referral
71	1	rappelle	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-03 23:28:55	sent	2026-09-03 23:28:55	2026-09-12 01:03:50	2026-09-12 01:03:50	\N	reminder
87	1			manual	\N	{"recipient_type":"manual","recipients_count":4,"recipient_client_ids":[2,1,7,4],"draft_step":1}	\N	\N	draft	2026-09-12 01:17:59	2026-09-12 01:17:59	\N	\N	referral
89	1	aaaa		manual	\N	{"recipient_type":"manual","recipients_count":4,"recipient_client_ids":[2,1,7,4],"draft_step":1}	\N	\N	draft	2026-09-21 20:03:32	2026-09-21 20:03:39	\N	\N	promotion
75	1	1aqq	\N	manual	\N	{"recipient_type":"manual","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-04 00:19:15	sent	2026-09-04 00:19:15	2026-09-28 16:56:18	\N	storage/campaigns/LwTFMeCN2RcpgvFT20xukWctlAUP8AdfyQfygnJr.png	promotion
76	1	aaaa	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-04 00:25:25	sent	2026-09-04 00:25:25	2026-09-28 16:56:18	\N	storage/campaigns/RliotDuJ0WWTXg8RgJY0GuWR5dyr3Iw7XH2Nrsg1.jpg	promotion
22	1	aaaa	aaa	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 12:28:56	sent	2026-09-02 12:28:56	2026-09-28 16:56:18	\N	storage/campaigns/iKbrjxUzMMywswGKgo7eFBmRPOuxWUBHKmUMq4Ij.jpg	promotion
26	1	aaaa	bbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:28:46	sent	2026-09-02 21:28:46	2026-09-28 16:56:18	\N	storage/campaigns/cE6rSBotsIgsMXvWCpi9zwDUg1ILhw0OwQoupR7r.jpg	promotion
34	1	aaaa	bbbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:49:20	sent	2026-09-02 21:49:20	2026-09-28 16:56:18	\N	storage/campaigns/1VRLeQRjBQ5bdYi5DEsWTye3Yy2v3v6lC37eNKdw.jpg	announcement
35	1	aaaaa	vbbh	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 21:52:59	sent	2026-09-02 21:52:59	2026-09-28 16:56:18	\N	storage/campaigns/J9NQlADBqe07tLuPUAMxMm1HjI7IuPd4dNePSUuv.jpg	promotion
40	1	aaaa	bbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	\N	2026-09-02 22:32:04	sent	2026-09-02 22:32:04	2026-09-28 16:56:18	\N	storage/campaigns/rv1GEZWNWLmUjh7kHOZahzjCH20OtV8dJb2qO9nr.jpg	promotion
77	1	aaa	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-04 00:27:04	sent	2026-09-04 00:27:04	2026-09-28 16:56:18	\N	storage/campaigns/vKM3Qq52mJI5YG52H2z4YFsRrL5OLjo2wJDrpzFW.jpg	promotion
78	1	aaa	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-04 00:28:08	sent	2026-09-04 00:28:08	2026-09-28 16:56:18	\N	storage/campaigns/DdXtE1f9LZVG2MAvYGUzYxxJfraMpAYjUqRSLaqx.jpg	promotion
51	14	aaaa	\N	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-03 00:32:37	sent	2026-09-03 00:32:37	2026-09-28 16:56:18	\N	storage/campaigns/GdIT0bPqelEhT8RQr6Bq8vqdtRFixxFdP8Q2hapI.jpg	promotion
37	1	22h	bbb	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	2026-09-02 22:07:00	2026-09-03 00:49:25	sent	2026-09-02 22:05:31	2026-09-28 16:56:18	\N	storage/campaigns/UjmPXYaCPTQAZGj96jQh2WrRMhvjmbiOlKGH6nLI.jpg	promotion
64	1	mmmmm	lllklloko	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[2,1,4],"draft_step":4}	\N	\N	draft	2026-09-03 02:34:17	2026-09-28 16:56:18	\N	storage/campaigns/MFJ6nQZJdvi4ndJDzFJwXdo6GJL5xW3d4PPrqafb.jpg	promotion
70	1	aaaa	bbbbb	manual	\N	{"recipient_type":"manual","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-03 23:25:19	sent	2026-09-03 23:25:19	2026-09-28 16:56:18	\N	storage/campaigns/7XZ8TGz8sz8zKQCFWX3mUa3qb7XjNJdgFfeoGwU6.jpg	promotion
65	1	Promo de weekend	\N	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[2,1,4]}	2026-09-03 10:13:00	2026-09-03 10:13:00	sent	2026-09-03 10:11:34	2026-09-28 16:56:18	2026-09-03 23:21:36	storage/campaigns/ZV9xSIotKqu0BKltimNXJQ1EsxVVX9jXCPH7imKD.jpg	promotion
67	1	Promo	aaaa	manual	\N	{"recipient_type":"manual","recipients_count":2,"recipient_client_ids":[4,7]}	2026-09-03 10:51:00	2026-09-03 10:51:01	sent	2026-09-03 10:50:03	2026-09-28 16:56:18	2026-09-03 23:21:35	storage/campaigns/Bm4CirAHsNWRCsR5Vw2lR0r1VV17RpPN0LcpJptI.jpg	promotion
79	1	0000	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-08 11:27:14	sent	2026-09-08 11:27:14	2026-09-28 16:56:18	\N	storage/campaigns/IgfKNLu16wA6RIZEoFzd8yfq3COm249M9KSdw3Kp.jpg	promotion
84	1	-30% cette semaine	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-09 23:23:56	sent	2026-09-09 23:23:56	2026-09-28 16:56:18	\N	storage/campaigns/ondaFloFXo6tVqw3rRopis6dy4bU8Fitcwi2Kpww.jpg	promotion
85	1	Promotion chez DigitalVision !!!	\N	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	2026-09-09 23:30:00	2026-09-09 23:30:00	sent	2026-09-09 23:27:58	2026-09-28 16:56:18	2026-09-12 00:07:59	storage/campaigns/8M0JjkY4k7Z6Fd9OYKSLl2ohPFKMngv7Y7ojLWlg.jpg	promotion
80	1	promoo	Découvrir notre promotion de l'année avec le numéro du directeur d'étude	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-09-09 23:21:26	sent	2026-09-09 23:21:26	2026-09-28 16:56:18	2026-09-12 01:13:34	storage/campaigns/7CsXR6qjkMK7y4Q944o9h2BvrnMcQNwMyJOphjiw.jpg	promotion
92	28	aaa	aaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-24 21:47:21	sent	2026-09-24 21:47:21	2026-09-28 16:56:18	2026-09-24 21:48:17	storage/campaigns/zujqDR67cIlSzMDHtU07Ga6WJkWZ16rH0IioUgbb.jpg	promotion
91	28	Offre spéciale	Profiter de notre offre	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[4]}	2026-09-24 22:40:00	\N	scheduled	2026-09-24 21:38:46	2026-09-28 16:56:18	2026-09-24 21:48:18	storage/campaigns/YpNjqVtILgerymkShUG3UtWmmHxY52oYSFtopCM1.jpg	promotion
93	31	T	M	manual	\N	\N	\N	\N	draft	2026-09-29 01:39:08	2026-09-29 01:39:08	\N	\N	information
102	38	avis	avis	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-10-01 18:07:34	sent	2026-10-01 18:07:34	2026-10-01 18:07:34	\N	\N	review
95	28	fcm test 🫨	aaa	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[4]}	2026-09-30 02:04:00	2026-09-30 02:04:01	sent	2026-09-30 01:53:53	2026-10-01 14:52:52	2026-10-01 14:52:52	http://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/JW7NgCQPy62fYfyEJg04ObuouAwCsHb6KEhtpYnM.jpg	promotion
99	28	Offre spéciale	aaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-10-01 14:54:14	sent	2026-10-01 14:54:14	2026-10-01 14:54:14	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/YjbTg91Up8sQIYnLlwQgcYd51i2dH1c0ygBvYJIo.jpg	promotion
96	28	fcm test 🫨	aaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-30 01:56:31	sent	2026-09-30 01:56:31	2026-10-15 18:16:52	2026-10-15 18:16:52	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/xbKERXUDCuiSNEw0Pw2qc75plIfwGJnQatA6HGey.jpg	promotion
101	38	aaaaa	aaaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-10-01 18:06:44	sent	2026-10-01 18:06:44	2026-10-01 18:06:44	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/JBDMrdFBITMc1hK1f3KHjSLFfwyODmLLIER0QRYW.jpg	promotion
98	28	aaa	aaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-10-01 15:50:55	sent	2026-09-30 02:00:45	2026-10-15 18:16:49	2026-10-15 18:16:49	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/sOLrv1SNtJtQi54XCB7NBzdCalWX6HKD3eAkCYPE.jpg	promotion
94	28	aaaa	bbbbb	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-09-29 22:58:51	sent	2026-09-29 22:58:51	2026-10-15 18:16:50	2026-10-15 18:16:50	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/0KFnj4KI18Z0elrftbjzLVoTVEweQrJH4ZWSk8y5.jpg	promotion
104	1	promooo	aaaaa	manual	\N	{"recipient_type":"all","recipients_count":5,"recipient_client_ids":[2,1,7,4,30]}	\N	2026-11-26 11:33:47	sent	2026-11-26 11:33:47	2026-11-26 11:33:47	\N	\N	promotion
106	28	Notez nous !!!	recommandez nous.	manual	\N	{"recipient_type":"all","recipients_count":15,"recipient_client_ids":[18,19,20,27,21,22,23,24,25,4,26,28,29,30,31]}	\N	2026-11-26 13:19:34	sent	2026-11-26 13:19:34	2026-11-26 13:19:34	\N	\N	review
88	1	Offre spéciale	C'est week-end rejoignez nous sur le Rooftop de notre établissement pour célébrer nos 10 ans d'ouverture au togo avec nos celebre ambassadeurs.	manual	\N	{"recipient_type":"all","recipients_count":4,"recipient_client_ids":[2,1,7,4]}	\N	2026-11-26 11:33:08	sent	2026-09-21 11:36:11	2026-11-26 11:33:08	\N	storage/campaigns/TzqrdRC5djXA9JUHSJZBGtuvJ8o35dd72Fscare1.jpg	promotion
103	28	offre spéciale	aaa	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-11-26 13:17:05	sent	2026-10-08 23:53:11	2026-11-26 13:17:05	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/6tqFM5pDqxPXEUqH0RN4BkDuxjAiiheB6SBj0j3F.jpg	promotion
105	44	promo	aaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 12:56:06	sent	2026-11-26 12:55:16	2026-11-26 12:56:06	\N	\N	promotion
97	28	Offre spéciale🤪	aaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[4]}	\N	2026-11-26 13:17:31	sent	2026-09-30 01:59:05	2026-11-26 13:17:31	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/v9FWFbdJ98o8EbetH2kgitQb7SPQkoqTciQT9K4v.jpg	promotion
108	28	pop promo	aaa	manual	\N	{"recipient_type":"all","recipients_count":16,"recipient_client_ids":[18,19,20,27,21,22,23,24,25,4,26,28,29,30,31,32]}	\N	2026-11-26 16:10:22	sent	2026-11-26 16:10:22	2026-11-26 16:10:22	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg	promotion
109	44	Offre spéciale	revenez	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 16:26:55	sent	2026-11-26 16:26:55	2026-11-26 16:26:55	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/gnDT8SzuYO9FU3kYM696aWOfasUeWlMUKmpnRAm3.jpg	reminder
110	44	aaaaa	aaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 16:27:59	sent	2026-11-26 16:27:59	2026-11-26 16:27:59	\N	\N	review
111	44	eeeeee	eeeee	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 16:28:15	sent	2026-11-26 16:28:15	2026-11-26 16:28:15	\N	\N	review
112	44	kkkkkk	kkkkkk	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 16:43:12	sent	2026-11-26 16:43:12	2026-11-26 16:43:12	\N	\N	review
113	44	iiiii	iiiiii	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 16:43:34	sent	2026-11-26 16:43:34	2026-11-26 16:43:34	\N	\N	review
114	44	qqqq	qqqq	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 16:44:02	sent	2026-11-26 16:44:02	2026-11-26 16:44:02	\N	\N	promotion
117	45	aaaa	aaaa	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[33]}	\N	2026-11-26 18:47:26	sent	2026-11-26 18:47:26	2026-11-26 18:47:26	\N	\N	review
118	45	ooooo	kkkkk	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[33]}	\N	2026-11-26 18:51:17	sent	2026-11-26 18:51:17	2026-11-26 18:51:17	\N	\N	reminder
119	28	revenez	aaaa	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 19:33:21	sent	2026-11-26 19:33:21	2026-11-26 19:33:21	\N	\N	reminder
122	29	Notif program	oooo	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 20:26:40	sent	2026-11-26 19:54:28	2026-11-26 20:26:40	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/aH2ImMQN9eggjUOhGaZ69GZsMCzS6lT8mgHW3AkJ.jpg	promotion
121	29	promooo	oooo	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 20:27:02	sent	2026-11-26 19:53:53	2026-11-26 20:27:02	\N	\N	promotion
123	29	notif web	notif	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 20:37:24	sent	2026-11-26 20:37:24	2026-11-26 20:37:24	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/ELWPM2QD6tP1gBQREPjek6CPhYF4va1Olar4DcMT.jpg	promotion
125	28	promo web	web	manual	\N	{"recipient_type":"all","recipients_count":16,"recipient_client_ids":[18,19,20,27,21,22,23,24,25,4,26,28,29,30,31,32]}	\N	2026-11-26 20:43:09	sent	2026-11-26 20:43:09	2026-11-26 20:43:09	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg	promotion
129	28	oooo	oooo	manual	\N	{"recipient_type":"manual","recipients_count":2,"recipient_client_ids":[31,32]}	\N	2026-11-26 21:32:05	sent	2026-11-26 21:32:05	2026-11-26 21:32:05	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/40qh6IFZobZekUgopDydN4tBu6OUIXlPT5snsvOg.jpg	promotion
116	28	iiii	hhhhh	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 20:52:16	sent	2026-11-26 17:20:23	2026-11-26 20:52:16	\N	\N	review
115	28	ssssq	sssss	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 20:57:40	sent	2026-11-26 17:19:16	2026-11-26 20:57:40	\N	\N	review
107	28	promo	aaa	manual	\N	{"recipient_type":"all","recipients_count":16,"recipient_client_ids":[18,19,20,27,21,22,23,24,25,4,26,28,29,30,31,32]}	\N	2026-11-26 20:57:59	sent	2026-11-26 16:02:05	2026-11-26 20:57:59	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg	promotion
120	29	aaaaa	oooo	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 21:10:38	sent	2026-11-26 19:53:15	2026-11-26 21:10:38	\N	\N	reminder
126	28	Offre week-end	abonnez vous	manual	\N	{"recipient_type":"all","recipients_count":16,"recipient_client_ids":[18,19,20,27,21,22,23,24,25,4,26,28,29,30,31,32]}	\N	2026-11-26 21:17:14	sent	2026-11-26 20:45:55	2026-11-26 21:17:14	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg	promotion
127	29	aoooo	oooo	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[31,32]}	\N	2026-11-26 21:22:05	sent	2026-11-26 21:11:16	2026-11-26 21:22:05	\N	\N	promotion
124	29	notif web 2	web 2	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-26 21:22:22	sent	2026-11-26 20:38:06	2026-11-26 21:22:22	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/ZweJU3zVdFJZ6xpgKYyJgB4UP4bzlbPy78sK1Sqp.jpg	promotion
131	28	fffff	jjjjjj	manual	\N	{"recipient_type":"manual","recipients_count":2,"recipient_client_ids":[31,32]}	\N	2026-11-27 08:15:10	sent	2026-11-26 21:34:23	2026-11-27 08:15:10	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/7glYzHvJeiS8r4vW4nPYGkBRvycMT77wRfApKgVN.jpg	promotion
133	29	vvvvv	vvvvvvv	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[31,32]}	\N	2026-11-27 08:08:47	sent	2026-11-26 21:51:21	2026-11-27 08:08:47	\N	\N	review
134	29	offre	offre	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[31,32]}	\N	2026-11-27 07:52:23	sent	2026-11-26 22:45:05	2026-11-27 07:52:23	\N	\N	reminder
128	29	ooooo	opoo	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[31,32]}	\N	2026-11-26 22:48:40	sent	2026-11-26 21:23:31	2026-11-26 22:48:40	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/KdkoEUX8LYC03vJKvHOPZBXxBIcma3EGnFEuVPQQ.jpg	promotion
130	28	ggggg	ggggg	manual	\N	{"recipient_type":"manual","recipients_count":16,"recipient_client_ids":[18,19,20,27,21,22,23,24,25,4,26,28,29,30,31,32]}	\N	2026-11-27 08:15:21	sent	2026-11-26 21:32:43	2026-11-27 08:15:21	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg	promotion
135	46	El papiro	pour tous	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[32]}	\N	2026-11-26 23:01:00	sent	2026-11-26 23:01:00	2026-11-26 23:01:00	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/ySp2OiPpqerDUcr5qGmByh2LIo6R983wFATiQTLc.jpg	promotion
132	29	ooooo	jjjjj	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[31,32]}	\N	2026-11-27 08:10:09	sent	2026-11-26 21:47:11	2026-11-27 08:10:09	\N	\N	review
136	28	Promotion A	Promotion A	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[31]}	\N	2026-11-27 08:44:13	sent	2026-11-27 08:39:02	2026-11-27 08:44:13	\N	\N	promotion
138	29	Offre C	Offre C	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,32,6]}	\N	2026-11-27 10:10:44	sent	2026-11-27 10:10:44	2026-11-27 10:10:44	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/xyZcBx6tMb7Ai6POuboq88jas0KlVmHpuNiouss9.jpg	promotion
139	29	Rappel A	Rappel A	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,32,6]}	\N	2026-11-27 10:14:02	sent	2026-11-27 10:14:02	2026-11-27 10:14:02	\N	\N	reminder
137	29	promo B	Promo B	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,32,6]}	\N	2026-11-27 10:15:30	sent	2026-11-27 10:09:09	2026-11-27 10:15:30	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/k12xklNxSLTqRWC8dXfz2G8wyY6s4E2rYE2TC9TB.jpg	promotion
140	29	Annonce A	Annonce A	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[31,32,6]}	\N	2026-11-27 10:20:32	sent	2026-11-27 10:19:16	2026-11-27 10:20:32	\N	http://distract-buffalo-mockup.ngrok-free.dev/api/media/campaigns/ZzpItRy9R72lZPulGvhvMDkxDrFmzmmZrgH1LOP9.jpg	promotion
141	29	Annonce B	Annonce B	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,32,6]}	\N	2026-11-27 10:21:07	sent	2026-11-27 10:21:07	2026-11-27 10:21:07	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/A9uDUC7pBYkC7MArRyv7XW0Q8N5Xbp2I4Cg95AKg.jpg	promotion
142	29	Annonce C	Annonce C	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,32,6]}	\N	2026-11-27 10:21:33	sent	2026-11-27 10:21:33	2026-11-27 10:21:33	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/qP2WBqETWqCm7dhbnTPaOfPz82H0ciWKp9T1SOZg.jpg	promotion
146	48	Offre D	Offre B	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 10:56:21	sent	2026-11-27 10:56:21	2026-11-27 10:56:21	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/2kcN0cb8BhhwRkcO2DCQS414Ltt121XTfMzZ3UHh.jpg	promotion
147	48	Offre E	Offre	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 10:57:34	sent	2026-11-27 10:57:34	2026-11-27 10:57:34	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/pOSSDD9bnSsKC852PmJOwWmoHh8uALgjmIo4Eqsd.jpg	promotion
148	48	Offre F	Offre F	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 10:58:47	sent	2026-11-27 10:58:47	2026-11-27 10:58:47	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/Qdqf1vhzzoRrVbPmO98TdwFUuu85FqC2oe7Svcy5.jpg	promotion
149	48	offre G	offre	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 11:00:32	sent	2026-11-27 11:00:32	2026-11-27 11:00:32	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/sZVifcZyvR9036hBAsihqdvs4EOZyworzrkiaKfU.jpg	promotion
150	48	Offre H	Offre H	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[6,33]}	\N	2026-11-27 11:02:08	sent	2026-11-27 11:02:08	2026-11-27 11:02:08	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/Hg3yQXrDULb4L91iUnfSAn3nRiXvvEmR3dZXNFWR.jpg	promotion
151	48	Offre I	Offre I	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[6,33]}	\N	2026-11-27 11:02:43	sent	2026-11-27 11:02:43	2026-11-27 11:02:43	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/NeTFDyGKZzlqQrSLPaJfZQNxHPwP6WJtea1VtzP6.jpg	promotion
152	48	Promo A	Promo A	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[6,33]}	\N	2026-11-27 11:12:43	sent	2026-11-27 11:12:43	2026-11-27 11:12:43	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/z1AtTYHadvZdp9xoRFFYnAqQPVUZfcHQA2TZLsIj.jpg	promotion
153	48	Promi B	Promo B	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[6,33]}	\N	2026-11-27 11:14:00	sent	2026-11-27 11:14:00	2026-11-27 11:14:00	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/PlXR6UIKXBfTmEYUYyQriNjZJAvOlrNsM9fws52A.jpg	promotion
154	48	Masterclass	Masterclass	manual	\N	{"recipient_type":"manual","recipients_count":2,"recipient_client_ids":[6,33]}	\N	2026-11-27 11:18:12	sent	2026-11-27 11:17:39	2026-11-27 11:18:12	\N	http://distract-buffalo-mockup.ngrok-free.dev/api/media/campaigns/PTAwX2ugRax60eAhu9dUm6lQGm6GcMJSDDUYWyDY.jpg	promotion
155	48	Promo Master	promo	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 11:59:22	sent	2026-11-27 11:23:28	2026-11-27 11:59:22	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/0bZCyK2IiT8ltA6GWtHjyCCz4w0wA36fCTDx2HjF.jpg	promotion
160	48	222222	222222	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[7]}	\N	2026-11-27 12:23:44	sent	2026-11-27 12:23:44	2026-11-27 12:23:44	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/r0ww0CAp03ziZMrnSQGalDGHlxaiqJSYdEtdNweZ.jpg	promotion
161	48	4444	444444	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[7]}	\N	2026-11-27 12:24:35	sent	2026-11-27 12:24:35	2026-11-27 12:24:35	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/fYV7bV0eoOftSD2vJ3Y0BC5M6mR75sb8H81GgR4e.jpg	promotion
162	48	666666666	666666666	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[7]}	\N	2026-11-27 12:26:37	sent	2026-11-27 12:26:37	2026-11-27 12:26:37	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/wMMKjFw6HcqdIGg8e1EHxYVJXZaHvpLStRxE0syk.jpg	promotion
156	48	special	special	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:10:54	sent	2026-11-27 12:10:54	2026-11-27 12:10:54	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/fbdiQLqL3xMxzN1RTwoPW8tWhEGR1PF6i0CVlhRy.jpg	promotion
143	48	Offre A	Offre B	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 12:11:44	sent	2026-11-27 10:54:13	2026-11-27 12:11:44	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/ZEpuV1Nobw30Mw8bQwTpO2rXsRi05TGGSI18okzj.jpg	promotion
144	48	Offre B	Offre B	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 12:14:00	sent	2026-11-27 10:55:03	2026-11-27 12:14:00	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/2GSIATIJJ2LXB7cTw85Fx7CijqyXQDYCOQTmEdhK.jpg	promotion
145	48	Offre C	Offre C	manual	\N	{"recipient_type":"all","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 12:15:46	sent	2026-11-27 10:55:21	2026-11-27 12:15:46	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/IuhzuklgkpjVY74b7SbhbFbVQhEOmmQ8YMqZXtnF.jpg	promotion
157	48	seul	😚☺️☺️☺️☺️☺️	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[33]}	\N	2026-11-27 12:20:06	sent	2026-11-27 12:20:06	2026-11-27 12:20:06	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/D5w7i5qZiWtoS7xVkJCo2mI8X0oiz2lwsXrJQ1eG.jpg	promotion
158	48	222222	222222	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[33]}	\N	2026-11-27 12:20:38	sent	2026-11-27 12:20:38	2026-11-27 12:20:38	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/UrVJrWfDyHVEYYtoGyBdfmX5U9sUKKE6qGXywKDf.jpg	promotion
159	48	444444	4444444	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[33]}	\N	2026-11-27 12:21:22	sent	2026-11-27 12:21:22	2026-11-27 12:21:22	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/lgCjcr5di0mOJQTraWv0WKBxPpkmQ0oNvBzSu9Ik.jpg	promotion
163	48	Promo A	Promo A	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:28:35	sent	2026-11-27 12:28:35	2026-11-27 12:28:35	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/rt4bZH5Sd5xjduxNmdOg0OsQIrORsLHExRJFO9h3.jpg	promotion
164	48	Promo B	Promo B	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:28:56	sent	2026-11-27 12:28:56	2026-11-27 12:28:56	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/IsLDOvu6vOYttR4FomIZND8AJ6ARJrdGL9Bnnjnb.jpg	promotion
165	48	Promo Atilio	Promo Atilio	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:31:00	sent	2026-11-27 12:31:00	2026-11-27 12:31:00	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/n3YKTjtFUxeQQG3Ni407E2cN9uuGfhj6NoZJ7N7O.jpg	promotion
166	48	Promo Atilio seul	Promo Atilio seul	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 12:31:35	sent	2026-11-27 12:31:35	2026-11-27 12:31:35	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/ZeQeL7IkfT8Wr7KElSeRfLE4ZcuTyqsHjtmR78ZJ.jpg	promotion
167	48	Promo C	Promo C	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:32:01	sent	2026-11-27 12:32:01	2026-11-27 12:32:01	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/U3nxZZnBEAi8lHY3zurUTrtYFLUrDhhrQaRNH5KR.jpg	promotion
168	48	Promo D	Promo D	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:32:22	sent	2026-11-27 12:32:22	2026-11-27 12:32:22	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/HCEVTqdTxYKJMeTxvljqLCmecfMuSOI3RYh9Ftcn.jpg	promotion
169	48	Promo F	Promo F	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:32:38	sent	2026-11-27 12:32:38	2026-11-27 12:32:38	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/g9GBShQyMj8SNhSmkoOBs0qNjMpgjL6w9hDwZF3g.jpg	promotion
170	48	ati seul	trttt	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:35:39	sent	2026-11-27 12:35:39	2026-11-27 12:35:39	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/UGYB0X1TYVWw5ZCdvNiPBLF2RPTxP2pTQhyx7gam.jpg	promotion
171	48	Promo D 2	Promo D 2	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[6]}	\N	2026-11-27 12:37:37	sent	2026-11-27 12:37:37	2026-11-27 12:37:37	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/Uq8J0pX5z2awCgnX8PGOr3xoh3LDBtscpCBGtHB0.jpg	promotion
172	48	Promo D1	Promo D1	manual	\N	{"recipient_type":"manual","recipients_count":1,"recipient_client_ids":[33]}	\N	2026-11-27 12:38:03	sent	2026-11-27 12:38:03	2026-11-27 12:38:03	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/vaUD2VQunBbqaQUWzq7hwp8cF58mKsSFP1PgHrsL.jpg	promotion
173	48	Tous promo	Tous promo	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 12:38:46	sent	2026-11-27 12:38:46	2026-11-27 12:38:46	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/GxHahhw4h6ILpNk3unhYV9zx31qQTFbWvyRau494.jpg	promotion
174	48	Reveil	reveil	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[6,33,7]}	\N	2026-11-27 18:25:54	sent	2026-11-27 14:17:32	2026-11-27 18:25:54	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/CT0Z7iZ8sU0bAub50RBcLXkfjyj1Jff32nJ2jUks.jpg	promotion
175	29	ooooo	aaaaa	manual	\N	{"recipient_type":"manual","recipients_count":3,"recipient_client_ids":[31,32,6]}	\N	2026-11-27 22:45:09	sent	2026-11-27 22:45:09	2026-11-27 22:45:09	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/JTW0TjinGGKkOI39YjA7KJQwIOvbCR7IW7WoyGwi.png	promotion
176	29	ooo	iiii	manual	\N	{"recipient_type":"manual","recipients_count":2,"recipient_client_ids":[32,6]}	\N	2026-11-27 22:45:57	sent	2026-11-27 22:45:57	2026-11-27 22:45:57	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/2MlRQ05ZAYjv50DYFPKcsbUm1jOjqrDfqotapGTo.jpg	promotion
178	50	Offre B	Offfee B	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[31,35]}	\N	2026-11-28 00:53:50	sent	2026-11-28 00:53:50	2026-11-28 00:53:50	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/h8LU1A2Vv1W0sOMOBmK6FZSx8w8UWsgBt3DZZqvI.png	promotion
179	50	Offre C	Offre C	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[31,35]}	\N	2026-11-28 00:57:06	sent	2026-11-28 00:57:06	2026-11-28 00:57:06	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/Dkbma7C5CeoiWx6Sh5yCWKeMYTEpbYzvJQwbLRMg.png	promotion
177	50	Offre A	Offre A	manual	\N	{"recipient_type":"all","recipients_count":2,"recipient_client_ids":[31,35]}	\N	2026-11-28 01:13:48	sent	2026-11-28 00:48:12	2026-11-28 01:13:48	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/wbKVOzG69Jv2b3izOGjhez9stvLJUGQsixQfLfKX.png	promotion
181	50	BBBB	BBBBB	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,35,1]}	\N	2026-11-28 01:16:26	sent	2026-11-28 01:16:26	2026-11-28 01:16:26	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/w3E35I6DFBw4kjXcN6IzR0CBTwWoCUyQw7gtrZAu.png	promotion
182	50	DDDD	DDDD	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,35,1]}	\N	2026-11-28 01:17:21	sent	2026-11-28 01:17:21	2026-11-28 01:17:21	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/woOres2dgXjX4ZP5VF3nUXmeqyikhTRDqtzswFDW.png	promotion
183	50	eeeee	eeeeee	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,35,1]}	\N	2026-11-28 01:22:37	sent	2026-11-28 01:22:37	2026-11-28 01:22:37	\N	\N	promotion
184	50	fFDFFF	FFFF	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,35,1]}	\N	2026-11-28 01:23:09	sent	2026-11-28 01:23:09	2026-11-28 01:23:09	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/Mlj6mXOIJReFX7H285StrOrAmnR1yAWQDuDMMGIf.png	promotion
180	50	aaa	aaaa	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,35,1]}	\N	2026-11-28 01:25:41	sent	2026-11-28 01:15:16	2026-11-28 01:25:41	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/fXuQw9XYGNFQabJH78YevfWZb1aT8QVd8Xz5Ki7N.png	promotion
185	50	111111	1111111	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,35,1]}	\N	2026-11-28 01:26:08	sent	2026-11-28 01:26:08	2026-11-28 01:26:08	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/bidAODTnNoXsVFCZOvTtWv7WgHxa3ixAf8gjri6t.png	promotion
186	50	Offre speciale ce matin	Venez chez nous !!!	manual	\N	{"recipient_type":"all","recipients_count":3,"recipient_client_ids":[31,35,1]}	\N	2026-11-28 10:06:27	sent	2026-11-28 10:06:27	2026-11-28 10:06:27	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/GVA7MHOZnjJbmphSJqunPGs4kEhpTO2cAxDvjGjK.png	promotion
187	28	Promo	Promo	manual	\N	{"recipient_type":"all","recipients_count":17,"recipient_client_ids":[18,19,20,27,21,22,23,24,25,4,26,28,29,30,1,31,32]}	\N	2026-11-28 12:20:40	sent	2026-11-28 12:20:40	2026-11-28 12:20:40	\N	https://distract-buffalo-mockup.ngrok-free.dev/storage/campaigns/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg	promotion
\.


--
-- Data for Name: notification_logs; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.notification_logs (id, notification_campaign_id, client_id, restaurant_id, channel, status, failure_reason, sent_at, created_at, updated_at) FROM stdin;
1	5	2	1	fcm	sent	\N	2026-08-29 19:44:23	2026-08-29 19:44:23	2026-08-29 19:44:23
2	5	1	1	fcm	sent	\N	2026-08-29 19:44:29	2026-08-29 19:44:29	2026-08-29 19:44:29
3	6	2	1	fcm	sent	\N	2026-08-29 19:45:08	2026-08-29 19:45:08	2026-08-29 19:45:08
4	7	1	1	fcm	sent	\N	2026-08-29 19:45:29	2026-08-29 19:45:29	2026-08-29 19:45:29
5	8	2	1	fcm	sent	\N	2026-08-29 19:55:24	2026-08-29 19:55:24	2026-08-29 19:55:24
6	8	1	1	fcm	sent	\N	2026-08-29 19:55:30	2026-08-29 19:55:30	2026-08-29 19:55:30
7	10	2	1	fcm	failed	fcm_send_failed	2026-08-29 23:53:11	2026-08-29 23:53:11	2026-08-29 23:53:11
8	10	1	1	fcm	sent	\N	2026-08-29 23:53:11	2026-08-29 23:53:11	2026-08-29 23:53:11
40	10	2	1	fcm	failed	no_device_token	2026-08-29 23:56:18	2026-08-29 23:56:18	2026-08-29 23:56:18
41	10	1	1	fcm	failed	fcm_send_failed	2026-08-29 23:56:23	2026-08-29 23:56:23	2026-08-29 23:56:23
42	11	2	1	fcm	failed	no_device_token	2026-08-31 23:47:55	2026-08-31 23:47:55	2026-08-31 23:47:55
43	11	1	1	fcm	sent	\N	2026-08-31 23:48:06	2026-08-31 23:48:06	2026-08-31 23:48:06
44	12	2	1	fcm	failed	no_device_token	2026-09-01 00:01:45	2026-09-01 00:01:45	2026-09-01 00:01:45
45	12	1	1	fcm	sent	\N	2026-09-01 00:01:50	2026-09-01 00:01:50	2026-09-01 00:01:50
46	14	4	15	fcm	sent	\N	2026-09-01 22:49:15	2026-09-01 22:49:15	2026-09-01 22:49:15
47	14	6	15	fcm	sent	\N	2026-09-01 22:49:20	2026-09-01 22:49:20	2026-09-01 22:49:20
48	\N	4	\N	fcm	sent	\N	2026-09-02 06:11:46	2026-09-02 06:11:46	2026-09-02 06:11:46
49	\N	4	\N	fcm	sent	\N	2026-09-02 06:11:52	2026-09-02 06:11:52	2026-09-02 06:11:52
50	15	4	11	fcm	sent	\N	2026-09-02 06:11:52	2026-09-02 06:11:52	2026-09-02 06:11:52
51	\N	4	\N	fcm	sent	\N	2026-09-02 06:59:03	2026-09-02 06:59:03	2026-09-02 06:59:03
52	\N	4	\N	fcm	sent	\N	2026-09-02 06:59:09	2026-09-02 06:59:09	2026-09-02 06:59:09
53	16	4	14	fcm	sent	\N	2026-09-02 06:59:09	2026-09-02 06:59:09	2026-09-02 06:59:09
54	\N	4	\N	fcm	sent	\N	2026-09-02 07:09:19	2026-09-02 07:09:19	2026-09-02 07:09:19
55	\N	4	\N	fcm	sent	\N	2026-09-02 07:09:25	2026-09-02 07:09:25	2026-09-02 07:09:25
56	17	4	14	fcm	sent	\N	2026-09-02 07:09:25	2026-09-02 07:09:25	2026-09-02 07:09:25
57	\N	4	\N	fcm	sent	\N	2026-09-02 07:10:36	2026-09-02 07:10:36	2026-09-02 07:10:36
58	\N	4	\N	fcm	sent	\N	2026-09-02 07:10:42	2026-09-02 07:10:42	2026-09-02 07:10:42
59	18	4	14	fcm	sent	\N	2026-09-02 07:10:42	2026-09-02 07:10:42	2026-09-02 07:10:42
60	\N	4	\N	fcm	sent	\N	2026-09-02 07:11:35	2026-09-02 07:11:35	2026-09-02 07:11:35
61	\N	4	\N	fcm	sent	\N	2026-09-02 07:11:41	2026-09-02 07:11:41	2026-09-02 07:11:41
62	19	4	14	fcm	sent	\N	2026-09-02 07:11:41	2026-09-02 07:11:41	2026-09-02 07:11:41
63	\N	4	\N	fcm	sent	\N	2026-09-02 11:52:38	2026-09-02 11:52:38	2026-09-02 11:52:38
64	\N	4	\N	fcm	sent	\N	2026-09-02 11:52:43	2026-09-02 11:52:43	2026-09-02 11:52:43
65	20	4	14	fcm	sent	\N	2026-09-02 11:52:43	2026-09-02 11:52:43	2026-09-02 11:52:43
66	\N	4	\N	fcm	sent	\N	2026-09-02 11:58:38	2026-09-02 11:58:38	2026-09-02 11:58:38
67	\N	4	\N	fcm	sent	\N	2026-09-02 11:58:44	2026-09-02 11:58:44	2026-09-02 11:58:44
68	21	4	14	fcm	sent	\N	2026-09-02 11:58:44	2026-09-02 11:58:44	2026-09-02 11:58:44
69	22	2	1	fcm	failed	no_device_token	2026-09-02 12:28:58	2026-09-02 12:28:58	2026-09-02 12:28:58
70	22	1	1	fcm	failed	no_device_token	2026-09-02 12:28:58	2026-09-02 12:28:58	2026-09-02 12:28:58
71	\N	4	\N	fcm	sent	\N	2026-09-02 12:29:03	2026-09-02 12:29:03	2026-09-02 12:29:03
72	\N	4	\N	fcm	sent	\N	2026-09-02 12:29:09	2026-09-02 12:29:09	2026-09-02 12:29:09
73	22	4	1	fcm	sent	\N	2026-09-02 12:29:09	2026-09-02 12:29:09	2026-09-02 12:29:09
74	23	2	1	fcm	failed	no_device_token	2026-09-02 12:29:36	2026-09-02 12:29:36	2026-09-02 12:29:36
75	23	1	1	fcm	failed	no_device_token	2026-09-02 12:29:36	2026-09-02 12:29:36	2026-09-02 12:29:36
76	\N	4	\N	fcm	sent	\N	2026-09-02 12:29:42	2026-09-02 12:29:42	2026-09-02 12:29:42
77	\N	4	\N	fcm	sent	\N	2026-09-02 12:29:47	2026-09-02 12:29:47	2026-09-02 12:29:47
78	23	4	1	fcm	sent	\N	2026-09-02 12:29:47	2026-09-02 12:29:47	2026-09-02 12:29:47
79	24	2	1	fcm	failed	no_device_token	2026-09-02 12:30:02	2026-09-02 12:30:02	2026-09-02 12:30:02
80	24	1	1	fcm	failed	no_device_token	2026-09-02 12:30:02	2026-09-02 12:30:02	2026-09-02 12:30:02
81	\N	4	\N	fcm	sent	\N	2026-09-02 12:30:03	2026-09-02 12:30:03	2026-09-02 12:30:03
82	\N	4	\N	fcm	sent	\N	2026-09-02 12:30:08	2026-09-02 12:30:08	2026-09-02 12:30:08
83	24	4	1	fcm	sent	\N	2026-09-02 12:30:08	2026-09-02 12:30:08	2026-09-02 12:30:08
84	25	2	1	fcm	failed	no_device_token	2026-09-02 12:30:17	2026-09-02 12:30:17	2026-09-02 12:30:17
85	25	1	1	fcm	failed	no_device_token	2026-09-02 12:30:17	2026-09-02 12:30:17	2026-09-02 12:30:17
86	\N	4	\N	fcm	sent	\N	2026-09-02 12:30:23	2026-09-02 12:30:23	2026-09-02 12:30:23
87	\N	4	\N	fcm	sent	\N	2026-09-02 12:30:28	2026-09-02 12:30:28	2026-09-02 12:30:28
88	25	4	1	fcm	sent	\N	2026-09-02 12:30:29	2026-09-02 12:30:29	2026-09-02 12:30:29
89	24	2	1	fcm	failed	no_device_token	2026-09-02 13:19:33	2026-09-02 13:19:33	2026-09-02 13:19:33
90	24	1	1	fcm	failed	no_device_token	2026-09-02 13:19:33	2026-09-02 13:19:33	2026-09-02 13:19:33
91	\N	4	\N	fcm	sent	\N	2026-09-02 13:19:45	2026-09-02 13:19:45	2026-09-02 13:19:45
92	\N	4	\N	fcm	sent	\N	2026-09-02 13:19:50	2026-09-02 13:19:50	2026-09-02 13:19:50
93	24	4	1	fcm	sent	\N	2026-09-02 13:19:50	2026-09-02 13:19:50	2026-09-02 13:19:50
94	26	2	1	fcm	failed	no_device_token	2026-09-02 21:28:48	2026-09-02 21:28:48	2026-09-02 21:28:48
95	26	1	1	fcm	failed	no_device_token	2026-09-02 21:28:48	2026-09-02 21:28:48	2026-09-02 21:28:48
96	\N	4	\N	fcm	sent	\N	2026-09-02 21:28:59	2026-09-02 21:28:59	2026-09-02 21:28:59
97	\N	4	\N	fcm	sent	\N	2026-09-02 21:29:05	2026-09-02 21:29:05	2026-09-02 21:29:05
98	26	4	1	fcm	sent	\N	2026-09-02 21:29:05	2026-09-02 21:29:05	2026-09-02 21:29:05
99	27	2	1	fcm	failed	no_device_token	2026-09-02 21:36:00	2026-09-02 21:36:00	2026-09-02 21:36:00
100	27	1	1	fcm	failed	no_device_token	2026-09-02 21:36:00	2026-09-02 21:36:00	2026-09-02 21:36:00
101	\N	4	\N	fcm	sent	\N	2026-09-02 21:36:06	2026-09-02 21:36:06	2026-09-02 21:36:06
102	\N	4	\N	fcm	sent	\N	2026-09-02 21:36:11	2026-09-02 21:36:11	2026-09-02 21:36:11
103	27	4	1	fcm	sent	\N	2026-09-02 21:36:11	2026-09-02 21:36:11	2026-09-02 21:36:11
104	28	2	1	fcm	failed	no_device_token	2026-09-02 21:36:47	2026-09-02 21:36:47	2026-09-02 21:36:47
105	28	1	1	fcm	failed	no_device_token	2026-09-02 21:36:47	2026-09-02 21:36:47	2026-09-02 21:36:47
106	\N	4	\N	fcm	sent	\N	2026-09-02 21:36:53	2026-09-02 21:36:53	2026-09-02 21:36:53
107	\N	4	\N	fcm	sent	\N	2026-09-02 21:36:59	2026-09-02 21:36:59	2026-09-02 21:36:59
108	28	4	1	fcm	sent	\N	2026-09-02 21:36:59	2026-09-02 21:36:59	2026-09-02 21:36:59
109	30	2	1	fcm	failed	no_device_token	2026-09-02 21:38:41	2026-09-02 21:38:41	2026-09-02 21:38:41
110	30	1	1	fcm	failed	no_device_token	2026-09-02 21:38:41	2026-09-02 21:38:41	2026-09-02 21:38:41
111	\N	4	\N	fcm	sent	\N	2026-09-02 21:38:47	2026-09-02 21:38:47	2026-09-02 21:38:47
112	\N	4	\N	fcm	sent	\N	2026-09-02 21:38:52	2026-09-02 21:38:52	2026-09-02 21:38:52
113	30	4	1	fcm	sent	\N	2026-09-02 21:38:52	2026-09-02 21:38:52	2026-09-02 21:38:52
114	32	2	1	fcm	failed	no_device_token	2026-09-02 21:44:14	2026-09-02 21:44:14	2026-09-02 21:44:14
115	32	1	1	fcm	failed	no_device_token	2026-09-02 21:44:14	2026-09-02 21:44:14	2026-09-02 21:44:14
116	\N	4	\N	fcm	sent	\N	2026-09-02 21:44:15	2026-09-02 21:44:15	2026-09-02 21:44:15
117	\N	4	\N	fcm	sent	\N	2026-09-02 21:44:20	2026-09-02 21:44:20	2026-09-02 21:44:20
118	32	4	1	fcm	sent	\N	2026-09-02 21:44:20	2026-09-02 21:44:20	2026-09-02 21:44:20
119	33	2	1	fcm	failed	no_device_token	2026-09-02 21:47:23	2026-09-02 21:47:23	2026-09-02 21:47:23
120	33	1	1	fcm	failed	no_device_token	2026-09-02 21:47:23	2026-09-02 21:47:23	2026-09-02 21:47:23
121	\N	4	\N	fcm	sent	\N	2026-09-02 21:47:29	2026-09-02 21:47:29	2026-09-02 21:47:29
122	\N	4	\N	fcm	sent	\N	2026-09-02 21:47:35	2026-09-02 21:47:35	2026-09-02 21:47:35
123	33	4	1	fcm	sent	\N	2026-09-02 21:47:35	2026-09-02 21:47:35	2026-09-02 21:47:35
124	34	2	1	fcm	failed	no_device_token	2026-09-02 21:49:20	2026-09-02 21:49:20	2026-09-02 21:49:20
125	34	1	1	fcm	failed	no_device_token	2026-09-02 21:49:20	2026-09-02 21:49:20	2026-09-02 21:49:20
126	\N	4	\N	fcm	sent	\N	2026-09-02 21:49:26	2026-09-02 21:49:26	2026-09-02 21:49:26
127	\N	4	\N	fcm	sent	\N	2026-09-02 21:49:31	2026-09-02 21:49:31	2026-09-02 21:49:31
128	34	4	1	fcm	sent	\N	2026-09-02 21:49:31	2026-09-02 21:49:31	2026-09-02 21:49:31
129	35	2	1	fcm	failed	no_device_token	2026-09-02 21:52:59	2026-09-02 21:52:59	2026-09-02 21:52:59
130	35	1	1	fcm	failed	no_device_token	2026-09-02 21:52:59	2026-09-02 21:52:59	2026-09-02 21:52:59
131	\N	4	\N	fcm	sent	\N	2026-09-02 21:53:04	2026-09-02 21:53:04	2026-09-02 21:53:04
132	\N	4	\N	fcm	sent	\N	2026-09-02 21:53:10	2026-09-02 21:53:10	2026-09-02 21:53:10
133	35	4	1	fcm	sent	\N	2026-09-02 21:53:10	2026-09-02 21:53:10	2026-09-02 21:53:10
134	36	2	1	fcm	failed	no_device_token	2026-09-02 21:55:28	2026-09-02 21:55:28	2026-09-02 21:55:28
135	36	1	1	fcm	failed	no_device_token	2026-09-02 21:55:28	2026-09-02 21:55:28	2026-09-02 21:55:28
136	\N	4	\N	fcm	sent	\N	2026-09-02 21:55:34	2026-09-02 21:55:34	2026-09-02 21:55:34
137	\N	4	\N	fcm	sent	\N	2026-09-02 21:55:39	2026-09-02 21:55:39	2026-09-02 21:55:39
138	36	4	1	fcm	sent	\N	2026-09-02 21:55:39	2026-09-02 21:55:39	2026-09-02 21:55:39
139	40	2	1	fcm	failed	no_device_token	2026-09-02 22:32:05	2026-09-02 22:32:05	2026-09-02 22:32:05
140	40	1	1	fcm	failed	no_device_token	2026-09-02 22:32:05	2026-09-02 22:32:05	2026-09-02 22:32:05
141	\N	4	\N	fcm	sent	\N	2026-09-02 22:32:10	2026-09-02 22:32:10	2026-09-02 22:32:10
142	\N	4	\N	fcm	sent	\N	2026-09-02 22:32:16	2026-09-02 22:32:16	2026-09-02 22:32:16
143	40	4	1	fcm	sent	\N	2026-09-02 22:32:16	2026-09-02 22:32:16	2026-09-02 22:32:16
144	42	2	1	fcm	failed	no_device_token	2026-09-02 23:02:09	2026-09-02 23:02:09	2026-09-02 23:02:09
145	42	1	1	fcm	failed	no_device_token	2026-09-02 23:02:09	2026-09-02 23:02:09	2026-09-02 23:02:09
146	\N	4	\N	fcm	sent	\N	2026-09-02 23:02:15	2026-09-02 23:02:15	2026-09-02 23:02:15
147	\N	4	\N	fcm	sent	\N	2026-09-02 23:02:20	2026-09-02 23:02:20	2026-09-02 23:02:20
148	42	4	1	fcm	sent	\N	2026-09-02 23:02:20	2026-09-02 23:02:20	2026-09-02 23:02:20
149	43	2	1	fcm	failed	no_device_token	2026-09-02 23:05:29	2026-09-02 23:05:29	2026-09-02 23:05:29
150	43	1	1	fcm	failed	no_device_token	2026-09-02 23:05:29	2026-09-02 23:05:29	2026-09-02 23:05:29
151	\N	4	\N	fcm	sent	\N	2026-09-02 23:05:35	2026-09-02 23:05:35	2026-09-02 23:05:35
152	\N	4	\N	fcm	sent	\N	2026-09-02 23:05:40	2026-09-02 23:05:40	2026-09-02 23:05:40
153	43	4	1	fcm	sent	\N	2026-09-02 23:05:40	2026-09-02 23:05:40	2026-09-02 23:05:40
154	44	2	1	fcm	failed	no_device_token	2026-09-02 23:06:04	2026-09-02 23:06:04	2026-09-02 23:06:04
155	44	1	1	fcm	failed	no_device_token	2026-09-02 23:06:04	2026-09-02 23:06:04	2026-09-02 23:06:04
156	\N	4	\N	fcm	sent	\N	2026-09-02 23:06:10	2026-09-02 23:06:10	2026-09-02 23:06:10
157	\N	4	\N	fcm	sent	\N	2026-09-02 23:06:15	2026-09-02 23:06:15	2026-09-02 23:06:15
158	44	4	1	fcm	sent	\N	2026-09-02 23:06:15	2026-09-02 23:06:15	2026-09-02 23:06:15
159	45	2	1	fcm	failed	no_device_token	2026-09-02 23:07:34	2026-09-02 23:07:34	2026-09-02 23:07:34
160	45	1	1	fcm	failed	no_device_token	2026-09-02 23:07:34	2026-09-02 23:07:34	2026-09-02 23:07:34
161	\N	4	\N	fcm	sent	\N	2026-09-02 23:07:40	2026-09-02 23:07:40	2026-09-02 23:07:40
162	\N	4	\N	fcm	sent	\N	2026-09-02 23:07:46	2026-09-02 23:07:46	2026-09-02 23:07:46
163	45	4	1	fcm	sent	\N	2026-09-02 23:07:46	2026-09-02 23:07:46	2026-09-02 23:07:46
164	46	2	1	fcm	failed	no_device_token	2026-09-02 23:07:56	2026-09-02 23:07:56	2026-09-02 23:07:56
165	46	1	1	fcm	failed	no_device_token	2026-09-02 23:07:56	2026-09-02 23:07:56	2026-09-02 23:07:56
166	\N	4	\N	fcm	sent	\N	2026-09-02 23:08:02	2026-09-02 23:08:02	2026-09-02 23:08:02
167	\N	4	\N	fcm	sent	\N	2026-09-02 23:08:09	2026-09-02 23:08:09	2026-09-02 23:08:09
168	46	4	1	fcm	sent	\N	2026-09-02 23:08:09	2026-09-02 23:08:09	2026-09-02 23:08:09
169	47	2	1	fcm	failed	no_device_token	2026-09-02 23:18:16	2026-09-02 23:18:16	2026-09-02 23:18:16
170	47	1	1	fcm	failed	no_device_token	2026-09-02 23:18:16	2026-09-02 23:18:16	2026-09-02 23:18:16
171	\N	4	\N	fcm	sent	\N	2026-09-02 23:18:22	2026-09-02 23:18:22	2026-09-02 23:18:22
172	\N	4	\N	fcm	sent	\N	2026-09-02 23:18:27	2026-09-02 23:18:27	2026-09-02 23:18:27
173	47	4	1	fcm	sent	\N	2026-09-02 23:18:27	2026-09-02 23:18:27	2026-09-02 23:18:27
174	48	2	1	fcm	failed	no_device_token	2026-09-02 23:20:43	2026-09-02 23:20:43	2026-09-02 23:20:43
175	48	1	1	fcm	failed	no_device_token	2026-09-02 23:20:43	2026-09-02 23:20:43	2026-09-02 23:20:43
176	\N	4	\N	fcm	sent	\N	2026-09-02 23:20:48	2026-09-02 23:20:48	2026-09-02 23:20:48
177	\N	4	\N	fcm	sent	\N	2026-09-02 23:20:54	2026-09-02 23:20:54	2026-09-02 23:20:54
178	48	4	1	fcm	sent	\N	2026-09-02 23:20:54	2026-09-02 23:20:54	2026-09-02 23:20:54
179	49	2	1	fcm	failed	no_device_token	2026-09-02 23:21:06	2026-09-02 23:21:06	2026-09-02 23:21:06
180	49	1	1	fcm	failed	no_device_token	2026-09-02 23:21:06	2026-09-02 23:21:06	2026-09-02 23:21:06
181	\N	4	\N	fcm	sent	\N	2026-09-02 23:21:11	2026-09-02 23:21:11	2026-09-02 23:21:11
182	\N	4	\N	fcm	sent	\N	2026-09-02 23:21:17	2026-09-02 23:21:17	2026-09-02 23:21:17
183	49	4	1	fcm	sent	\N	2026-09-02 23:21:17	2026-09-02 23:21:17	2026-09-02 23:21:17
184	\N	4	\N	fcm	sent	\N	2026-09-02 23:33:10	2026-09-02 23:33:10	2026-09-02 23:33:10
185	\N	4	\N	fcm	sent	\N	2026-09-02 23:33:15	2026-09-02 23:33:15	2026-09-02 23:33:15
186	50	4	1	fcm	sent	\N	2026-09-02 23:33:15	2026-09-02 23:33:15	2026-09-02 23:33:15
187	\N	4	\N	fcm	sent	\N	2026-09-03 00:32:50	2026-09-03 00:32:50	2026-09-03 00:32:50
188	\N	4	\N	fcm	sent	\N	2026-09-03 00:32:56	2026-09-03 00:32:56	2026-09-03 00:32:56
189	51	4	14	fcm	sent	\N	2026-09-03 00:32:56	2026-09-03 00:32:56	2026-09-03 00:32:56
190	52	2	1	fcm	failed	no_device_token	2026-09-03 00:39:15	2026-09-03 00:39:15	2026-09-03 00:39:15
191	52	1	1	fcm	failed	no_device_token	2026-09-03 00:39:15	2026-09-03 00:39:15	2026-09-03 00:39:15
192	\N	4	\N	fcm	sent	\N	2026-09-03 00:39:21	2026-09-03 00:39:21	2026-09-03 00:39:21
193	\N	4	\N	fcm	sent	\N	2026-09-03 00:39:26	2026-09-03 00:39:26	2026-09-03 00:39:26
194	52	4	1	fcm	sent	\N	2026-09-03 00:39:26	2026-09-03 00:39:26	2026-09-03 00:39:26
195	9	2	1	fcm	failed	no_device_token	2026-09-03 00:49:28	2026-09-03 00:49:28	2026-09-03 00:49:28
196	9	1	1	fcm	failed	no_device_token	2026-09-03 00:49:28	2026-09-03 00:49:28	2026-09-03 00:49:28
197	13	2	1	fcm	failed	no_device_token	2026-09-03 00:49:29	2026-09-03 00:49:29	2026-09-03 00:49:29
198	13	1	1	fcm	failed	no_device_token	2026-09-03 00:49:29	2026-09-03 00:49:29	2026-09-03 00:49:29
199	37	2	1	fcm	failed	no_device_token	2026-09-03 00:49:29	2026-09-03 00:49:29	2026-09-03 00:49:29
200	37	1	1	fcm	failed	no_device_token	2026-09-03 00:49:29	2026-09-03 00:49:29	2026-09-03 00:49:29
201	\N	4	\N	fcm	sent	\N	2026-09-03 00:49:34	2026-09-03 00:49:34	2026-09-03 00:49:34
202	\N	4	\N	fcm	sent	\N	2026-09-03 00:49:40	2026-09-03 00:49:40	2026-09-03 00:49:40
203	37	4	1	fcm	sent	\N	2026-09-03 00:49:40	2026-09-03 00:49:40	2026-09-03 00:49:40
204	53	2	1	fcm	failed	no_device_token	2026-09-03 00:49:40	2026-09-03 00:49:40	2026-09-03 00:49:40
205	53	1	1	fcm	failed	no_device_token	2026-09-03 00:49:40	2026-09-03 00:49:40	2026-09-03 00:49:40
206	\N	4	\N	fcm	sent	\N	2026-09-03 00:49:45	2026-09-03 00:49:45	2026-09-03 00:49:45
207	\N	4	\N	fcm	sent	\N	2026-09-03 00:49:51	2026-09-03 00:49:51	2026-09-03 00:49:51
208	53	4	1	fcm	sent	\N	2026-09-03 00:49:51	2026-09-03 00:49:51	2026-09-03 00:49:51
209	55	2	1	fcm	failed	no_device_token	2026-09-03 01:04:09	2026-09-03 01:04:09	2026-09-03 01:04:09
210	55	1	1	fcm	failed	no_device_token	2026-09-03 01:04:09	2026-09-03 01:04:09	2026-09-03 01:04:09
211	\N	4	\N	fcm	sent	\N	2026-09-03 01:04:14	2026-09-03 01:04:14	2026-09-03 01:04:14
212	\N	4	\N	fcm	sent	\N	2026-09-03 01:04:19	2026-09-03 01:04:19	2026-09-03 01:04:19
213	55	4	1	fcm	sent	\N	2026-09-03 01:04:19	2026-09-03 01:04:19	2026-09-03 01:04:19
214	\N	4	\N	fcm	sent	\N	2026-09-03 01:21:13	2026-09-03 01:21:13	2026-09-03 01:21:13
215	\N	4	\N	fcm	sent	\N	2026-09-03 01:21:19	2026-09-03 01:21:19	2026-09-03 01:21:19
216	54	4	1	fcm	sent	\N	2026-09-03 01:21:19	2026-09-03 01:21:19	2026-09-03 01:21:19
217	56	2	1	fcm	failed	no_device_token	2026-09-03 01:21:19	2026-09-03 01:21:19	2026-09-03 01:21:19
218	56	1	1	fcm	failed	no_device_token	2026-09-03 01:21:19	2026-09-03 01:21:19	2026-09-03 01:21:19
219	\N	4	\N	fcm	sent	\N	2026-09-03 01:21:24	2026-09-03 01:21:24	2026-09-03 01:21:24
220	\N	4	\N	fcm	sent	\N	2026-09-03 01:21:30	2026-09-03 01:21:30	2026-09-03 01:21:30
221	56	4	1	fcm	sent	\N	2026-09-03 01:21:30	2026-09-03 01:21:30	2026-09-03 01:21:30
222	57	2	1	fcm	failed	no_device_token	2026-09-03 01:30:02	2026-09-03 01:30:02	2026-09-03 01:30:02
223	57	1	1	fcm	failed	no_device_token	2026-09-03 01:30:02	2026-09-03 01:30:02	2026-09-03 01:30:02
224	\N	4	\N	fcm	sent	\N	2026-09-03 01:30:07	2026-09-03 01:30:07	2026-09-03 01:30:07
225	\N	4	\N	fcm	sent	\N	2026-09-03 01:30:13	2026-09-03 01:30:13	2026-09-03 01:30:13
226	57	4	1	fcm	sent	\N	2026-09-03 01:30:13	2026-09-03 01:30:13	2026-09-03 01:30:13
227	65	2	1	fcm	failed	no_device_token	2026-09-03 10:13:03	2026-09-03 10:13:03	2026-09-03 10:13:03
228	65	1	1	fcm	failed	no_device_token	2026-09-03 10:13:03	2026-09-03 10:13:03	2026-09-03 10:13:03
229	\N	4	\N	fcm	sent	\N	2026-09-03 10:13:14	2026-09-03 10:13:14	2026-09-03 10:13:14
230	\N	4	\N	fcm	sent	\N	2026-09-03 10:13:20	2026-09-03 10:13:20	2026-09-03 10:13:20
231	65	4	1	fcm	sent	\N	2026-09-03 10:13:20	2026-09-03 10:13:20	2026-09-03 10:13:20
232	66	2	1	fcm	failed	no_device_token	2026-09-03 10:30:03	2026-09-03 10:30:03	2026-09-03 10:30:03
233	66	1	1	fcm	failed	no_device_token	2026-09-03 10:30:03	2026-09-03 10:30:03	2026-09-03 10:30:03
234	\N	4	\N	fcm	sent	\N	2026-09-03 10:30:09	2026-09-03 10:30:09	2026-09-03 10:30:09
235	\N	4	\N	fcm	sent	\N	2026-09-03 10:30:15	2026-09-03 10:30:15	2026-09-03 10:30:15
236	66	4	1	fcm	sent	\N	2026-09-03 10:30:15	2026-09-03 10:30:15	2026-09-03 10:30:15
237	68	2	1	fcm	failed	no_device_token	2026-09-03 10:50:28	2026-09-03 10:50:28	2026-09-03 10:50:28
238	68	1	1	fcm	failed	no_device_token	2026-09-03 10:50:28	2026-09-03 10:50:28	2026-09-03 10:50:28
239	\N	4	\N	fcm	sent	\N	2026-09-03 10:50:34	2026-09-03 10:50:34	2026-09-03 10:50:34
240	\N	4	\N	fcm	sent	\N	2026-09-03 10:50:40	2026-09-03 10:50:40	2026-09-03 10:50:40
241	68	4	1	fcm	sent	\N	2026-09-03 10:50:40	2026-09-03 10:50:40	2026-09-03 10:50:40
242	\N	7	\N	fcm	sent	\N	2026-09-03 10:50:46	2026-09-03 10:50:46	2026-09-03 10:50:46
243	68	7	1	fcm	sent	\N	2026-09-03 10:50:46	2026-09-03 10:50:46	2026-09-03 10:50:46
244	\N	4	\N	fcm	sent	\N	2026-09-03 10:51:06	2026-09-03 10:51:06	2026-09-03 10:51:06
245	\N	4	\N	fcm	sent	\N	2026-09-03 10:51:12	2026-09-03 10:51:12	2026-09-03 10:51:12
246	67	4	1	fcm	sent	\N	2026-09-03 10:51:12	2026-09-03 10:51:12	2026-09-03 10:51:12
247	\N	7	\N	fcm	sent	\N	2026-09-03 10:51:17	2026-09-03 10:51:17	2026-09-03 10:51:17
248	67	7	1	fcm	sent	\N	2026-09-03 10:51:17	2026-09-03 10:51:17	2026-09-03 10:51:17
249	69	2	1	fcm	failed	no_device_token	2026-09-03 10:53:00	2026-09-03 10:53:00	2026-09-03 10:53:00
250	69	1	1	fcm	failed	no_device_token	2026-09-03 10:53:00	2026-09-03 10:53:00	2026-09-03 10:53:00
251	\N	4	\N	fcm	sent	\N	2026-09-03 10:53:05	2026-09-03 10:53:05	2026-09-03 10:53:05
252	\N	4	\N	fcm	sent	\N	2026-09-03 10:53:11	2026-09-03 10:53:11	2026-09-03 10:53:11
253	69	4	1	fcm	sent	\N	2026-09-03 10:53:11	2026-09-03 10:53:11	2026-09-03 10:53:11
254	\N	7	\N	fcm	sent	\N	2026-09-03 10:53:16	2026-09-03 10:53:16	2026-09-03 10:53:16
255	69	7	1	fcm	sent	\N	2026-09-03 10:53:16	2026-09-03 10:53:16	2026-09-03 10:53:16
256	\N	4	\N	fcm	sent	\N	2026-09-03 15:45:05	2026-09-03 15:45:05	2026-09-03 15:45:05
257	\N	4	\N	fcm	sent	\N	2026-09-03 16:04:55	2026-09-03 16:04:55	2026-09-03 16:04:55
258	\N	4	\N	fcm	sent	\N	2026-09-03 16:07:27	2026-09-03 16:07:27	2026-09-03 16:07:27
259	\N	4	\N	fcm	sent	\N	2026-09-03 16:13:27	2026-09-03 16:13:27	2026-09-03 16:13:27
260	\N	4	\N	fcm	sent	\N	2026-09-03 16:15:14	2026-09-03 16:15:14	2026-09-03 16:15:14
261	70	2	1	fcm	failed	no_device_token	2026-09-03 23:25:20	2026-09-03 23:25:20	2026-09-03 23:25:20
262	70	1	1	fcm	failed	no_device_token	2026-09-03 23:25:20	2026-09-03 23:25:20	2026-09-03 23:25:20
263	\N	7	\N	fcm	sent	\N	2026-09-03 23:25:31	2026-09-03 23:25:31	2026-09-03 23:25:31
264	70	7	1	fcm	sent	\N	2026-09-03 23:25:31	2026-09-03 23:25:31	2026-09-03 23:25:31
265	\N	4	\N	fcm	sent	\N	2026-09-03 23:25:37	2026-09-03 23:25:37	2026-09-03 23:25:37
266	70	4	1	fcm	sent	\N	2026-09-03 23:25:37	2026-09-03 23:25:37	2026-09-03 23:25:37
267	71	2	1	fcm	failed	no_device_token	2026-09-03 23:28:55	2026-09-03 23:28:55	2026-09-03 23:28:55
268	71	1	1	fcm	failed	no_device_token	2026-09-03 23:28:55	2026-09-03 23:28:55	2026-09-03 23:28:55
269	\N	7	\N	fcm	sent	\N	2026-09-03 23:29:01	2026-09-03 23:29:01	2026-09-03 23:29:01
270	71	7	1	fcm	sent	\N	2026-09-03 23:29:01	2026-09-03 23:29:01	2026-09-03 23:29:01
271	\N	4	\N	fcm	sent	\N	2026-09-03 23:29:07	2026-09-03 23:29:07	2026-09-03 23:29:07
272	71	4	1	fcm	sent	\N	2026-09-03 23:29:07	2026-09-03 23:29:07	2026-09-03 23:29:07
273	72	2	1	fcm	failed	no_device_token	2026-09-03 23:29:07	2026-09-03 23:29:07	2026-09-03 23:29:07
274	72	1	1	fcm	failed	no_device_token	2026-09-03 23:29:07	2026-09-03 23:29:07	2026-09-03 23:29:07
275	\N	7	\N	fcm	sent	\N	2026-09-03 23:29:12	2026-09-03 23:29:12	2026-09-03 23:29:12
276	72	7	1	fcm	sent	\N	2026-09-03 23:29:12	2026-09-03 23:29:12	2026-09-03 23:29:12
277	\N	4	\N	fcm	sent	\N	2026-09-03 23:29:18	2026-09-03 23:29:18	2026-09-03 23:29:18
278	72	4	1	fcm	sent	\N	2026-09-03 23:29:18	2026-09-03 23:29:18	2026-09-03 23:29:18
279	73	2	1	fcm	failed	no_device_token	2026-09-03 23:29:45	2026-09-03 23:29:45	2026-09-03 23:29:45
280	73	1	1	fcm	failed	no_device_token	2026-09-03 23:29:45	2026-09-03 23:29:45	2026-09-03 23:29:45
281	\N	7	\N	fcm	sent	\N	2026-09-03 23:29:45	2026-09-03 23:29:45	2026-09-03 23:29:45
282	73	7	1	fcm	sent	\N	2026-09-03 23:29:45	2026-09-03 23:29:45	2026-09-03 23:29:45
283	\N	4	\N	fcm	sent	\N	2026-09-03 23:29:51	2026-09-03 23:29:51	2026-09-03 23:29:51
284	73	4	1	fcm	sent	\N	2026-09-03 23:29:51	2026-09-03 23:29:51	2026-09-03 23:29:51
285	74	2	1	fcm	failed	no_device_token	2026-09-03 23:30:00	2026-09-03 23:30:00	2026-09-03 23:30:00
286	74	1	1	fcm	failed	no_device_token	2026-09-03 23:30:00	2026-09-03 23:30:00	2026-09-03 23:30:00
287	\N	7	\N	fcm	sent	\N	2026-09-03 23:30:05	2026-09-03 23:30:05	2026-09-03 23:30:05
288	74	7	1	fcm	sent	\N	2026-09-03 23:30:05	2026-09-03 23:30:05	2026-09-03 23:30:05
289	\N	4	\N	fcm	sent	\N	2026-09-03 23:30:11	2026-09-03 23:30:11	2026-09-03 23:30:11
290	74	4	1	fcm	sent	\N	2026-09-03 23:30:11	2026-09-03 23:30:11	2026-09-03 23:30:11
291	75	2	1	fcm	failed	no_device_token	2026-09-04 00:19:16	2026-09-04 00:19:16	2026-09-04 00:19:16
292	75	1	1	fcm	failed	no_device_token	2026-09-04 00:19:16	2026-09-04 00:19:16	2026-09-04 00:19:16
293	\N	7	\N	fcm	sent	\N	2026-09-04 00:19:17	2026-09-04 00:19:17	2026-09-04 00:19:17
294	75	7	1	fcm	sent	\N	2026-09-04 00:19:17	2026-09-04 00:19:17	2026-09-04 00:19:17
295	75	4	1	fcm	failed	fcm_send_failed	2026-09-04 00:19:23	2026-09-04 00:19:23	2026-09-04 00:19:23
296	76	2	1	fcm	failed	no_device_token	2026-09-04 00:25:27	2026-09-04 00:25:27	2026-09-04 00:25:27
297	76	1	1	fcm	failed	no_device_token	2026-09-04 00:25:27	2026-09-04 00:25:27	2026-09-04 00:25:27
298	\N	7	\N	fcm	sent	\N	2026-09-04 00:25:39	2026-09-04 00:25:39	2026-09-04 00:25:39
299	76	7	1	fcm	sent	\N	2026-09-04 00:25:39	2026-09-04 00:25:39	2026-09-04 00:25:39
300	76	4	1	fcm	failed	no_device_token	2026-09-04 00:25:39	2026-09-04 00:25:39	2026-09-04 00:25:39
301	77	2	1	fcm	failed	no_device_token	2026-09-04 00:27:06	2026-09-04 00:27:06	2026-09-04 00:27:06
302	77	1	1	fcm	failed	no_device_token	2026-09-04 00:27:06	2026-09-04 00:27:06	2026-09-04 00:27:06
303	\N	7	\N	fcm	sent	\N	2026-09-04 00:27:12	2026-09-04 00:27:12	2026-09-04 00:27:12
304	77	7	1	fcm	sent	\N	2026-09-04 00:27:12	2026-09-04 00:27:12	2026-09-04 00:27:12
305	\N	4	\N	fcm	sent	\N	2026-09-04 00:27:17	2026-09-04 00:27:17	2026-09-04 00:27:17
306	77	4	1	fcm	sent	\N	2026-09-04 00:27:17	2026-09-04 00:27:17	2026-09-04 00:27:17
307	78	2	1	fcm	failed	no_device_token	2026-09-04 00:28:09	2026-09-04 00:28:09	2026-09-04 00:28:09
308	78	1	1	fcm	failed	no_device_token	2026-09-04 00:28:09	2026-09-04 00:28:09	2026-09-04 00:28:09
309	\N	7	\N	fcm	sent	\N	2026-09-04 00:28:14	2026-09-04 00:28:14	2026-09-04 00:28:14
310	78	7	1	fcm	sent	\N	2026-09-04 00:28:14	2026-09-04 00:28:14	2026-09-04 00:28:14
311	\N	4	\N	fcm	sent	\N	2026-09-04 00:28:19	2026-09-04 00:28:19	2026-09-04 00:28:19
312	78	4	1	fcm	sent	\N	2026-09-04 00:28:19	2026-09-04 00:28:19	2026-09-04 00:28:19
313	79	2	1	fcm	failed	no_device_token	2026-09-08 11:27:17	2026-09-08 11:27:17	2026-09-08 11:27:17
314	79	1	1	fcm	failed	no_device_token	2026-09-08 11:27:17	2026-09-08 11:27:17	2026-09-08 11:27:17
315	\N	7	\N	fcm	sent	\N	2026-09-08 11:27:29	2026-09-08 11:27:29	2026-09-08 11:27:29
316	79	7	1	fcm	sent	\N	2026-09-08 11:27:29	2026-09-08 11:27:29	2026-09-08 11:27:29
317	\N	4	\N	fcm	sent	\N	2026-09-08 11:27:35	2026-09-08 11:27:35	2026-09-08 11:27:35
318	\N	4	\N	fcm	sent	\N	2026-09-08 11:27:40	2026-09-08 11:27:40	2026-09-08 11:27:40
319	79	4	1	fcm	sent	\N	2026-09-08 11:27:46	2026-09-08 11:27:46	2026-09-08 11:27:46
320	80	2	1	fcm	failed	no_device_token	2026-09-09 23:21:27	2026-09-09 23:21:27	2026-09-09 23:21:27
321	80	1	1	fcm	failed	no_device_token	2026-09-09 23:21:27	2026-09-09 23:21:27	2026-09-09 23:21:27
322	\N	7	\N	fcm	sent	\N	2026-09-09 23:21:39	2026-09-09 23:21:39	2026-09-09 23:21:39
323	80	7	1	fcm	sent	\N	2026-09-09 23:21:39	2026-09-09 23:21:39	2026-09-09 23:21:39
324	\N	4	\N	fcm	sent	\N	2026-09-09 23:21:44	2026-09-09 23:21:44	2026-09-09 23:21:44
325	\N	4	\N	fcm	sent	\N	2026-09-09 23:21:50	2026-09-09 23:21:50	2026-09-09 23:21:50
326	\N	4	\N	fcm	sent	\N	2026-09-09 23:21:55	2026-09-09 23:21:55	2026-09-09 23:21:55
327	80	4	1	fcm	sent	\N	2026-09-09 23:21:55	2026-09-09 23:21:55	2026-09-09 23:21:55
328	81	2	1	fcm	failed	no_device_token	2026-09-09 23:22:16	2026-09-09 23:22:16	2026-09-09 23:22:16
329	81	1	1	fcm	failed	no_device_token	2026-09-09 23:22:17	2026-09-09 23:22:17	2026-09-09 23:22:17
330	\N	7	\N	fcm	sent	\N	2026-09-09 23:22:22	2026-09-09 23:22:22	2026-09-09 23:22:22
331	81	7	1	fcm	sent	\N	2026-09-09 23:22:22	2026-09-09 23:22:22	2026-09-09 23:22:22
332	\N	4	\N	fcm	sent	\N	2026-09-09 23:22:28	2026-09-09 23:22:28	2026-09-09 23:22:28
333	\N	4	\N	fcm	sent	\N	2026-09-09 23:22:33	2026-09-09 23:22:33	2026-09-09 23:22:33
334	\N	4	\N	fcm	sent	\N	2026-09-09 23:22:39	2026-09-09 23:22:39	2026-09-09 23:22:39
335	81	4	1	fcm	sent	\N	2026-09-09 23:22:39	2026-09-09 23:22:39	2026-09-09 23:22:39
336	82	2	1	fcm	failed	no_device_token	2026-09-09 23:22:57	2026-09-09 23:22:57	2026-09-09 23:22:57
337	82	1	1	fcm	failed	no_device_token	2026-09-09 23:22:57	2026-09-09 23:22:57	2026-09-09 23:22:57
338	\N	7	\N	fcm	sent	\N	2026-09-09 23:23:03	2026-09-09 23:23:03	2026-09-09 23:23:03
339	82	7	1	fcm	sent	\N	2026-09-09 23:23:03	2026-09-09 23:23:03	2026-09-09 23:23:03
340	\N	4	\N	fcm	sent	\N	2026-09-09 23:23:08	2026-09-09 23:23:08	2026-09-09 23:23:08
341	\N	4	\N	fcm	sent	\N	2026-09-09 23:23:14	2026-09-09 23:23:14	2026-09-09 23:23:14
342	\N	4	\N	fcm	sent	\N	2026-09-09 23:23:19	2026-09-09 23:23:19	2026-09-09 23:23:19
343	82	4	1	fcm	sent	\N	2026-09-09 23:23:19	2026-09-09 23:23:19	2026-09-09 23:23:19
344	83	2	1	fcm	failed	no_device_token	2026-09-09 23:23:19	2026-09-09 23:23:19	2026-09-09 23:23:19
345	83	1	1	fcm	failed	no_device_token	2026-09-09 23:23:19	2026-09-09 23:23:19	2026-09-09 23:23:19
346	\N	7	\N	fcm	sent	\N	2026-09-09 23:23:25	2026-09-09 23:23:25	2026-09-09 23:23:25
347	83	7	1	fcm	sent	\N	2026-09-09 23:23:25	2026-09-09 23:23:25	2026-09-09 23:23:25
348	\N	4	\N	fcm	sent	\N	2026-09-09 23:23:30	2026-09-09 23:23:30	2026-09-09 23:23:30
349	\N	4	\N	fcm	sent	\N	2026-09-09 23:23:36	2026-09-09 23:23:36	2026-09-09 23:23:36
350	\N	4	\N	fcm	sent	\N	2026-09-09 23:23:41	2026-09-09 23:23:41	2026-09-09 23:23:41
351	83	4	1	fcm	sent	\N	2026-09-09 23:23:41	2026-09-09 23:23:41	2026-09-09 23:23:41
352	84	2	1	fcm	failed	no_device_token	2026-09-09 23:23:56	2026-09-09 23:23:56	2026-09-09 23:23:56
353	84	1	1	fcm	failed	no_device_token	2026-09-09 23:23:56	2026-09-09 23:23:56	2026-09-09 23:23:56
354	\N	7	\N	fcm	sent	\N	2026-09-09 23:24:02	2026-09-09 23:24:02	2026-09-09 23:24:02
355	84	7	1	fcm	sent	\N	2026-09-09 23:24:02	2026-09-09 23:24:02	2026-09-09 23:24:02
356	\N	4	\N	fcm	sent	\N	2026-09-09 23:24:07	2026-09-09 23:24:07	2026-09-09 23:24:07
357	\N	4	\N	fcm	sent	\N	2026-09-09 23:24:13	2026-09-09 23:24:13	2026-09-09 23:24:13
358	\N	4	\N	fcm	sent	\N	2026-09-09 23:24:18	2026-09-09 23:24:18	2026-09-09 23:24:18
359	84	4	1	fcm	sent	\N	2026-09-09 23:24:18	2026-09-09 23:24:18	2026-09-09 23:24:18
360	85	2	1	fcm	failed	no_device_token	2026-09-09 23:30:02	2026-09-09 23:30:02	2026-09-09 23:30:02
361	85	1	1	fcm	failed	no_device_token	2026-09-09 23:30:02	2026-09-09 23:30:02	2026-09-09 23:30:02
362	\N	7	\N	fcm	sent	\N	2026-09-09 23:30:07	2026-09-09 23:30:07	2026-09-09 23:30:07
363	85	7	1	fcm	sent	\N	2026-09-09 23:30:07	2026-09-09 23:30:07	2026-09-09 23:30:07
364	\N	4	\N	fcm	sent	\N	2026-09-09 23:30:13	2026-09-09 23:30:13	2026-09-09 23:30:13
365	\N	4	\N	fcm	sent	\N	2026-09-09 23:30:18	2026-09-09 23:30:18	2026-09-09 23:30:18
366	\N	4	\N	fcm	sent	\N	2026-09-09 23:30:23	2026-09-09 23:30:23	2026-09-09 23:30:23
367	85	4	1	fcm	sent	\N	2026-09-09 23:30:23	2026-09-09 23:30:23	2026-09-09 23:30:23
368	86	2	1	fcm	failed	no_device_token	2026-09-10 17:21:32	2026-09-10 17:21:32	2026-09-10 17:21:32
369	86	1	1	fcm	failed	no_device_token	2026-09-10 17:21:32	2026-09-10 17:21:32	2026-09-10 17:21:32
370	\N	7	\N	fcm	sent	\N	2026-09-10 17:21:38	2026-09-10 17:21:38	2026-09-10 17:21:38
371	86	7	1	fcm	sent	\N	2026-09-10 17:21:38	2026-09-10 17:21:38	2026-09-10 17:21:38
372	\N	4	\N	fcm	sent	\N	2026-09-10 17:21:43	2026-09-10 17:21:43	2026-09-10 17:21:43
373	\N	4	\N	fcm	sent	\N	2026-09-10 17:21:49	2026-09-10 17:21:49	2026-09-10 17:21:49
374	\N	4	\N	fcm	sent	\N	2026-09-10 17:21:54	2026-09-10 17:21:54	2026-09-10 17:21:54
375	86	4	1	fcm	sent	\N	2026-09-10 17:21:54	2026-09-10 17:21:54	2026-09-10 17:21:54
376	88	2	1	fcm	failed	no_device_token	2026-09-21 11:36:14	2026-09-21 11:36:14	2026-09-21 11:36:14
377	88	1	1	fcm	failed	no_device_token	2026-09-21 11:36:14	2026-09-21 11:36:14	2026-09-21 11:36:14
378	\N	7	\N	fcm	sent	\N	2026-09-21 11:36:26	2026-09-21 11:36:26	2026-09-21 11:36:26
379	88	7	1	fcm	sent	\N	2026-09-21 11:36:26	2026-09-21 11:36:26	2026-09-21 11:36:26
380	\N	4	\N	fcm	sent	\N	2026-09-21 11:36:37	2026-09-21 11:36:37	2026-09-21 11:36:37
381	\N	4	\N	fcm	sent	\N	2026-09-21 11:36:42	2026-09-21 11:36:42	2026-09-21 11:36:42
382	\N	4	\N	fcm	sent	\N	2026-09-21 11:36:48	2026-09-21 11:36:48	2026-09-21 11:36:48
383	88	4	1	fcm	sent	\N	2026-09-21 11:36:48	2026-09-21 11:36:48	2026-09-21 11:36:48
384	\N	4	\N	fcm	sent	\N	2026-09-24 21:36:22	2026-09-24 21:36:22	2026-09-24 21:36:22
385	\N	4	\N	fcm	sent	\N	2026-09-24 21:36:27	2026-09-24 21:36:27	2026-09-24 21:36:27
387	\N	4	\N	fcm	sent	\N	2026-09-24 21:47:27	2026-09-24 21:47:27	2026-09-24 21:47:27
388	\N	4	\N	fcm	sent	\N	2026-09-24 21:47:33	2026-09-24 21:47:33	2026-09-24 21:47:33
389	92	4	28	fcm	sent	\N	2026-09-24 21:47:33	2026-09-24 21:47:33	2026-09-24 21:47:33
386	\N	4	28	fcm	sent	\N	2026-09-24 21:36:27	2026-09-24 21:36:27	2026-09-24 21:48:13
390	94	4	28	fcm	sent	\N	2026-09-29 22:59:27	2026-09-29 22:59:27	2026-09-29 22:59:27
391	96	4	28	fcm	sent	\N	2026-09-30 01:56:49	2026-09-30 01:56:49	2026-09-30 01:56:49
392	97	4	28	fcm	sent	\N	2026-09-30 01:59:16	2026-09-30 01:59:16	2026-09-30 01:59:16
393	98	4	28	fcm	sent	\N	2026-09-30 02:00:58	2026-09-30 02:00:58	2026-09-30 02:00:58
394	95	4	28	fcm	sent	\N	2026-09-30 02:04:12	2026-09-30 02:04:12	2026-09-30 02:04:12
395	99	4	28	fcm	sent	\N	2026-10-01 14:54:43	2026-10-01 14:54:43	2026-10-01 14:54:43
397	98	4	28	fcm	sent	\N	2026-10-01 15:51:13	2026-10-01 15:51:13	2026-10-01 15:51:13
398	101	4	38	fcm	sent	\N	2026-10-01 18:07:09	2026-10-01 18:07:09	2026-10-01 18:07:09
399	102	4	38	fcm	sent	\N	2026-10-01 18:07:53	2026-10-01 18:07:53	2026-10-01 18:07:53
400	103	4	28	fcm	sent	\N	2026-10-08 23:53:36	2026-10-08 23:53:36	2026-10-08 23:53:36
401	103	4	28	fcm	sent	\N	2026-10-09 00:13:46	2026-10-09 00:13:46	2026-10-09 00:13:46
396	\N	4	28	fcm	sent	\N	2026-10-01 15:44:52	2026-10-01 15:44:52	2026-10-15 18:16:47
402	97	4	28	fcm	sent	\N	2026-10-23 07:28:05	2026-10-23 07:28:05	2026-10-23 07:28:05
403	103	4	28	fcm	sent	\N	2026-10-24 10:30:22	2026-10-24 10:30:22	2026-10-24 10:30:22
404	103	4	28	fcm	sent	\N	2026-11-25 23:42:23	2026-11-25 23:42:23	2026-11-25 23:42:23
405	97	4	28	fcm	sent	\N	2026-11-25 23:43:47	2026-11-25 23:43:47	2026-11-25 23:43:47
406	88	2	1	fcm	failed	no_device_token	2026-11-26 11:33:11	2026-11-26 11:33:11	2026-11-26 11:33:11
407	88	1	1	fcm	failed	no_device_token	2026-11-26 11:33:11	2026-11-26 11:33:11	2026-11-26 11:33:11
408	104	2	1	fcm	failed	no_device_token	2026-11-26 11:33:50	2026-11-26 11:33:50	2026-11-26 11:33:50
409	104	1	1	fcm	failed	no_device_token	2026-11-26 11:33:50	2026-11-26 11:33:50	2026-11-26 11:33:50
410	104	7	1	fcm	sent	\N	2026-11-26 11:34:01	2026-11-26 11:34:01	2026-11-26 11:34:01
411	104	4	1	fcm	sent	\N	2026-11-26 11:34:12	2026-11-26 11:34:12	2026-11-26 11:34:12
412	104	30	1	fcm	failed	no_device_token	2026-11-26 11:34:13	2026-11-26 11:34:13	2026-11-26 11:34:13
413	105	31	44	fcm	failed	no_device_token	2026-11-26 12:55:19	2026-11-26 12:55:19	2026-11-26 12:55:19
414	105	31	44	fcm	failed	no_device_token	2026-11-26 12:55:55	2026-11-26 12:55:55	2026-11-26 12:55:55
415	105	31	44	fcm	failed	no_device_token	2026-11-26 12:56:07	2026-11-26 12:56:07	2026-11-26 12:56:07
416	103	4	28	fcm	sent	\N	2026-11-26 13:17:35	2026-11-26 13:17:35	2026-11-26 13:17:35
417	97	4	28	fcm	sent	\N	2026-11-26 13:17:46	2026-11-26 13:17:46	2026-11-26 13:17:46
418	106	18	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
419	106	19	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
420	106	20	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
421	106	27	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
422	106	21	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
423	106	22	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
424	106	23	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
425	106	24	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
426	106	25	28	fcm	failed	no_device_token	2026-11-26 13:19:35	2026-11-26 13:19:35	2026-11-26 13:19:35
427	106	4	28	fcm	sent	\N	2026-11-26 13:19:47	2026-11-26 13:19:47	2026-11-26 13:19:47
428	106	26	28	fcm	failed	no_device_token	2026-11-26 13:19:47	2026-11-26 13:19:47	2026-11-26 13:19:47
429	106	28	28	fcm	failed	no_device_token	2026-11-26 13:19:47	2026-11-26 13:19:47	2026-11-26 13:19:47
430	106	29	28	fcm	failed	no_device_token	2026-11-26 13:19:47	2026-11-26 13:19:47	2026-11-26 13:19:47
431	106	30	28	fcm	failed	no_device_token	2026-11-26 13:19:47	2026-11-26 13:19:47	2026-11-26 13:19:47
432	106	31	28	fcm	failed	no_device_token	2026-11-26 13:19:47	2026-11-26 13:19:47	2026-11-26 13:19:47
433	106	21	28	fcm	failed	no_device_token	2026-11-26 14:18:00	2026-11-26 14:18:00	2026-11-26 14:18:00
434	106	22	28	fcm	failed	no_device_token	2026-11-26 14:18:00	2026-11-26 14:18:00	2026-11-26 14:18:00
435	106	23	28	fcm	failed	no_device_token	2026-11-26 14:18:00	2026-11-26 14:18:00	2026-11-26 14:18:00
436	106	24	28	fcm	failed	no_device_token	2026-11-26 14:18:01	2026-11-26 14:18:01	2026-11-26 14:18:01
437	106	25	28	fcm	failed	no_device_token	2026-11-26 14:18:01	2026-11-26 14:18:01	2026-11-26 14:18:01
438	106	4	28	fcm	sent	\N	2026-11-26 14:18:18	2026-11-26 14:18:18	2026-11-26 14:18:18
439	106	26	28	fcm	failed	no_device_token	2026-11-26 14:18:18	2026-11-26 14:18:18	2026-11-26 14:18:18
440	106	28	28	fcm	failed	no_device_token	2026-11-26 14:18:18	2026-11-26 14:18:18	2026-11-26 14:18:18
441	106	29	28	fcm	failed	no_device_token	2026-11-26 14:18:18	2026-11-26 14:18:18	2026-11-26 14:18:18
442	106	30	28	fcm	failed	no_device_token	2026-11-26 14:18:18	2026-11-26 14:18:18	2026-11-26 14:18:18
443	106	31	28	fcm	failed	no_device_token	2026-11-26 14:18:18	2026-11-26 14:18:18	2026-11-26 14:18:18
444	107	18	28	fcm	failed	no_device_token	2026-11-26 16:02:07	2026-11-26 16:02:07	2026-11-26 16:02:07
445	107	19	28	fcm	failed	no_device_token	2026-11-26 16:02:07	2026-11-26 16:02:07	2026-11-26 16:02:07
446	107	20	28	fcm	failed	no_device_token	2026-11-26 16:02:07	2026-11-26 16:02:07	2026-11-26 16:02:07
447	107	27	28	fcm	failed	no_device_token	2026-11-26 16:02:08	2026-11-26 16:02:08	2026-11-26 16:02:08
448	107	21	28	fcm	failed	no_device_token	2026-11-26 16:02:08	2026-11-26 16:02:08	2026-11-26 16:02:08
449	107	22	28	fcm	failed	no_device_token	2026-11-26 16:02:08	2026-11-26 16:02:08	2026-11-26 16:02:08
450	107	23	28	fcm	failed	no_device_token	2026-11-26 16:02:08	2026-11-26 16:02:08	2026-11-26 16:02:08
451	107	24	28	fcm	failed	no_device_token	2026-11-26 16:02:08	2026-11-26 16:02:08	2026-11-26 16:02:08
452	107	25	28	fcm	failed	no_device_token	2026-11-26 16:02:08	2026-11-26 16:02:08	2026-11-26 16:02:08
453	107	4	28	fcm	sent	\N	2026-11-26 16:02:25	2026-11-26 16:02:25	2026-11-26 16:02:25
454	107	26	28	fcm	failed	no_device_token	2026-11-26 16:02:25	2026-11-26 16:02:25	2026-11-26 16:02:25
455	107	28	28	fcm	failed	no_device_token	2026-11-26 16:02:25	2026-11-26 16:02:25	2026-11-26 16:02:25
456	107	29	28	fcm	failed	no_device_token	2026-11-26 16:02:25	2026-11-26 16:02:25	2026-11-26 16:02:25
457	107	30	28	fcm	failed	no_device_token	2026-11-26 16:02:25	2026-11-26 16:02:25	2026-11-26 16:02:25
458	107	31	28	fcm	failed	no_device_token	2026-11-26 16:02:25	2026-11-26 16:02:25	2026-11-26 16:02:25
459	107	32	28	fcm	failed	no_device_token	2026-11-26 16:02:25	2026-11-26 16:02:25	2026-11-26 16:02:25
460	107	18	28	fcm	failed	no_device_token	2026-11-26 16:08:02	2026-11-26 16:08:02	2026-11-26 16:08:02
461	107	19	28	fcm	failed	no_device_token	2026-11-26 16:08:03	2026-11-26 16:08:03	2026-11-26 16:08:03
462	107	20	28	fcm	failed	no_device_token	2026-11-26 16:08:03	2026-11-26 16:08:03	2026-11-26 16:08:03
463	107	27	28	fcm	failed	no_device_token	2026-11-26 16:08:03	2026-11-26 16:08:03	2026-11-26 16:08:03
464	107	21	28	fcm	failed	no_device_token	2026-11-26 16:08:03	2026-11-26 16:08:03	2026-11-26 16:08:03
465	107	22	28	fcm	failed	no_device_token	2026-11-26 16:08:03	2026-11-26 16:08:03	2026-11-26 16:08:03
466	107	23	28	fcm	failed	no_device_token	2026-11-26 16:08:03	2026-11-26 16:08:03	2026-11-26 16:08:03
467	107	24	28	fcm	failed	no_device_token	2026-11-26 16:08:03	2026-11-26 16:08:03	2026-11-26 16:08:03
468	107	25	28	fcm	failed	no_device_token	2026-11-26 16:08:03	2026-11-26 16:08:03	2026-11-26 16:08:03
469	107	4	28	fcm	sent	\N	2026-11-26 16:08:14	2026-11-26 16:08:14	2026-11-26 16:08:14
470	107	26	28	fcm	failed	no_device_token	2026-11-26 16:08:14	2026-11-26 16:08:14	2026-11-26 16:08:14
471	107	28	28	fcm	failed	no_device_token	2026-11-26 16:08:14	2026-11-26 16:08:14	2026-11-26 16:08:14
472	107	29	28	fcm	failed	no_device_token	2026-11-26 16:08:14	2026-11-26 16:08:14	2026-11-26 16:08:14
473	107	30	28	fcm	failed	no_device_token	2026-11-26 16:08:14	2026-11-26 16:08:14	2026-11-26 16:08:14
474	107	31	28	fcm	failed	no_device_token	2026-11-26 16:08:14	2026-11-26 16:08:14	2026-11-26 16:08:14
475	107	32	28	fcm	failed	no_device_token	2026-11-26 16:08:14	2026-11-26 16:08:14	2026-11-26 16:08:14
476	107	18	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
477	107	19	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
478	107	20	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
479	107	27	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
480	107	21	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
481	107	22	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
482	107	23	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
483	107	24	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
484	107	25	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
485	107	26	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
486	107	28	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
487	107	29	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
488	107	30	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
489	107	31	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
490	107	32	28	fcm	failed	no_device_token	2026-11-26 16:10:00	2026-11-26 16:10:00	2026-11-26 16:10:00
491	108	18	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
492	108	19	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
493	108	20	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
494	108	27	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
495	108	21	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
496	108	22	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
497	108	23	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
498	108	24	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
499	108	25	28	fcm	failed	no_device_token	2026-11-26 16:10:24	2026-11-26 16:10:24	2026-11-26 16:10:24
500	108	4	28	fcm	sent	\N	2026-11-26 16:10:36	2026-11-26 16:10:36	2026-11-26 16:10:36
501	108	26	28	fcm	failed	no_device_token	2026-11-26 16:10:36	2026-11-26 16:10:36	2026-11-26 16:10:36
502	108	28	28	fcm	failed	no_device_token	2026-11-26 16:10:36	2026-11-26 16:10:36	2026-11-26 16:10:36
503	108	29	28	fcm	failed	no_device_token	2026-11-26 16:10:36	2026-11-26 16:10:36	2026-11-26 16:10:36
504	108	30	28	fcm	failed	no_device_token	2026-11-26 16:10:36	2026-11-26 16:10:36	2026-11-26 16:10:36
505	108	31	28	fcm	failed	no_device_token	2026-11-26 16:10:36	2026-11-26 16:10:36	2026-11-26 16:10:36
506	108	32	28	fcm	failed	no_device_token	2026-11-26 16:10:36	2026-11-26 16:10:36	2026-11-26 16:10:36
507	109	31	44	fcm	failed	no_device_token	2026-11-26 16:26:58	2026-11-26 16:26:58	2026-11-26 16:26:58
508	110	31	44	fcm	failed	no_device_token	2026-11-26 16:28:01	2026-11-26 16:28:01	2026-11-26 16:28:01
509	111	31	44	fcm	failed	no_device_token	2026-11-26 16:28:16	2026-11-26 16:28:16	2026-11-26 16:28:16
510	112	31	44	fcm	sent	\N	2026-11-26 16:43:20	2026-11-26 16:43:20	2026-11-26 16:43:20
511	113	31	44	fcm	sent	\N	2026-11-26 16:43:41	2026-11-26 16:43:41	2026-11-26 16:43:41
512	114	31	44	fcm	sent	\N	2026-11-26 16:44:11	2026-11-26 16:44:11	2026-11-26 16:44:11
513	115	31	28	fcm	sent	\N	2026-11-26 17:19:35	2026-11-26 17:19:35	2026-11-26 17:19:35
514	116	31	28	fcm	sent	\N	2026-11-26 17:20:30	2026-11-26 17:20:30	2026-11-26 17:20:30
515	\N	33	\N	fcm	sent	\N	2026-11-26 18:46:49	2026-11-26 18:46:49	2026-11-26 18:46:49
516	117	33	45	fcm	sent	\N	2026-11-26 18:47:34	2026-11-26 18:47:34	2026-11-26 18:47:34
517	118	33	45	fcm	sent	\N	2026-11-26 18:51:26	2026-11-26 18:51:26	2026-11-26 18:51:26
518	119	31	28	fcm	sent	\N	2026-11-26 19:33:29	2026-11-26 19:33:29	2026-11-26 19:33:29
519	\N	31	\N	fcm	sent	\N	2026-11-26 19:52:53	2026-11-26 19:52:53	2026-11-26 19:52:53
520	\N	31	\N	fcm	sent	\N	2026-11-26 19:53:29	2026-11-26 19:53:29	2026-11-26 19:53:29
521	\N	31	\N	fcm	sent	\N	2026-11-26 19:54:03	2026-11-26 19:54:03	2026-11-26 19:54:03
522	120	31	29	fcm	sent	\N	2026-11-26 19:54:15	2026-11-26 19:54:15	2026-11-26 19:54:15
523	121	31	29	fcm	sent	\N	2026-11-26 19:54:20	2026-11-26 19:54:20	2026-11-26 19:54:20
524	122	31	29	fcm	sent	\N	2026-11-26 19:54:35	2026-11-26 19:54:35	2026-11-26 19:54:35
525	122	31	29	fcm	sent	\N	2026-11-26 20:26:48	2026-11-26 20:26:48	2026-11-26 20:26:48
526	121	31	29	fcm	sent	\N	2026-11-26 20:27:09	2026-11-26 20:27:09	2026-11-26 20:27:09
527	123	31	29	fcm	sent	\N	2026-11-26 20:37:37	2026-11-26 20:37:37	2026-11-26 20:37:37
528	124	31	29	fcm	sent	\N	2026-11-26 20:38:13	2026-11-26 20:38:13	2026-11-26 20:38:13
529	125	18	28	fcm	failed	no_device_token	2026-11-26 20:43:11	2026-11-26 20:43:11	2026-11-26 20:43:11
530	125	19	28	fcm	failed	no_device_token	2026-11-26 20:43:11	2026-11-26 20:43:11	2026-11-26 20:43:11
531	125	20	28	fcm	failed	no_device_token	2026-11-26 20:43:11	2026-11-26 20:43:11	2026-11-26 20:43:11
532	125	27	28	fcm	failed	no_device_token	2026-11-26 20:43:11	2026-11-26 20:43:11	2026-11-26 20:43:11
533	125	21	28	fcm	failed	no_device_token	2026-11-26 20:43:11	2026-11-26 20:43:11	2026-11-26 20:43:11
534	125	22	28	fcm	failed	no_device_token	2026-11-26 20:43:11	2026-11-26 20:43:11	2026-11-26 20:43:11
535	125	23	28	fcm	failed	no_device_token	2026-11-26 20:43:12	2026-11-26 20:43:12	2026-11-26 20:43:12
536	125	24	28	fcm	failed	no_device_token	2026-11-26 20:43:12	2026-11-26 20:43:12	2026-11-26 20:43:12
537	125	25	28	fcm	failed	no_device_token	2026-11-26 20:43:12	2026-11-26 20:43:12	2026-11-26 20:43:12
538	125	4	28	fcm	sent	\N	2026-11-26 20:43:23	2026-11-26 20:43:23	2026-11-26 20:43:23
539	125	26	28	fcm	failed	no_device_token	2026-11-26 20:43:24	2026-11-26 20:43:24	2026-11-26 20:43:24
540	125	28	28	fcm	failed	no_device_token	2026-11-26 20:43:24	2026-11-26 20:43:24	2026-11-26 20:43:24
541	125	29	28	fcm	failed	no_device_token	2026-11-26 20:43:24	2026-11-26 20:43:24	2026-11-26 20:43:24
542	125	30	28	fcm	failed	no_device_token	2026-11-26 20:43:24	2026-11-26 20:43:24	2026-11-26 20:43:24
543	125	31	28	fcm	sent	\N	2026-11-26 20:43:36	2026-11-26 20:43:36	2026-11-26 20:43:36
544	125	32	28	fcm	failed	no_device_token	2026-11-26 20:43:36	2026-11-26 20:43:36	2026-11-26 20:43:36
545	126	18	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
546	126	19	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
547	126	20	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
548	126	27	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
549	126	21	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
550	126	22	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
551	126	23	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
552	126	24	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
553	126	25	28	fcm	failed	no_device_token	2026-11-26 20:45:58	2026-11-26 20:45:58	2026-11-26 20:45:58
554	126	4	28	fcm	sent	\N	2026-11-26 20:46:10	2026-11-26 20:46:10	2026-11-26 20:46:10
555	126	26	28	fcm	failed	no_device_token	2026-11-26 20:46:10	2026-11-26 20:46:10	2026-11-26 20:46:10
556	126	28	28	fcm	failed	no_device_token	2026-11-26 20:46:10	2026-11-26 20:46:10	2026-11-26 20:46:10
557	126	29	28	fcm	failed	no_device_token	2026-11-26 20:46:10	2026-11-26 20:46:10	2026-11-26 20:46:10
558	126	30	28	fcm	failed	no_device_token	2026-11-26 20:46:10	2026-11-26 20:46:10	2026-11-26 20:46:10
559	126	31	28	fcm	sent	\N	2026-11-26 20:46:16	2026-11-26 20:46:16	2026-11-26 20:46:16
560	126	32	28	fcm	failed	no_device_token	2026-11-26 20:46:16	2026-11-26 20:46:16	2026-11-26 20:46:16
561	126	18	28	fcm	failed	no_device_token	2026-11-26 20:51:50	2026-11-26 20:51:50	2026-11-26 20:51:50
562	126	19	28	fcm	failed	no_device_token	2026-11-26 20:51:50	2026-11-26 20:51:50	2026-11-26 20:51:50
563	126	20	28	fcm	failed	no_device_token	2026-11-26 20:51:50	2026-11-26 20:51:50	2026-11-26 20:51:50
564	126	27	28	fcm	failed	no_device_token	2026-11-26 20:51:50	2026-11-26 20:51:50	2026-11-26 20:51:50
565	126	21	28	fcm	failed	no_device_token	2026-11-26 20:51:50	2026-11-26 20:51:50	2026-11-26 20:51:50
566	126	22	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
567	126	23	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
568	126	24	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
569	126	25	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
570	126	26	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
571	126	28	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
572	126	29	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
573	126	30	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
574	126	32	28	fcm	failed	no_device_token	2026-11-26 20:51:51	2026-11-26 20:51:51	2026-11-26 20:51:51
575	126	18	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
576	126	19	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
577	126	20	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
578	126	27	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
579	126	21	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
580	126	22	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
581	126	23	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
582	126	24	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
583	126	25	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
584	126	26	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
585	126	28	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
586	126	29	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
587	126	30	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
588	126	32	28	fcm	failed	no_device_token	2026-11-26 20:52:03	2026-11-26 20:52:03	2026-11-26 20:52:03
589	116	31	28	fcm	sent	\N	2026-11-26 20:52:35	2026-11-26 20:52:35	2026-11-26 20:52:35
590	115	31	28	fcm	sent	\N	2026-11-26 20:57:48	2026-11-26 20:57:48	2026-11-26 20:57:48
591	107	18	28	fcm	failed	no_device_token	2026-11-26 20:58:00	2026-11-26 20:58:00	2026-11-26 20:58:00
592	107	19	28	fcm	failed	no_device_token	2026-11-26 20:58:00	2026-11-26 20:58:00	2026-11-26 20:58:00
593	107	20	28	fcm	failed	no_device_token	2026-11-26 20:58:00	2026-11-26 20:58:00	2026-11-26 20:58:00
594	107	27	28	fcm	failed	no_device_token	2026-11-26 20:58:00	2026-11-26 20:58:00	2026-11-26 20:58:00
595	107	21	28	fcm	failed	no_device_token	2026-11-26 20:58:00	2026-11-26 20:58:00	2026-11-26 20:58:00
596	107	22	28	fcm	failed	no_device_token	2026-11-26 20:58:00	2026-11-26 20:58:00	2026-11-26 20:58:00
597	107	23	28	fcm	failed	no_device_token	2026-11-26 20:58:00	2026-11-26 20:58:00	2026-11-26 20:58:00
598	107	24	28	fcm	failed	no_device_token	2026-11-26 20:58:01	2026-11-26 20:58:01	2026-11-26 20:58:01
599	107	25	28	fcm	failed	no_device_token	2026-11-26 20:58:01	2026-11-26 20:58:01	2026-11-26 20:58:01
600	107	4	28	fcm	sent	\N	2026-11-26 20:58:12	2026-11-26 20:58:12	2026-11-26 20:58:12
601	107	26	28	fcm	failed	no_device_token	2026-11-26 20:58:12	2026-11-26 20:58:12	2026-11-26 20:58:12
602	107	28	28	fcm	failed	no_device_token	2026-11-26 20:58:12	2026-11-26 20:58:12	2026-11-26 20:58:12
603	107	29	28	fcm	failed	no_device_token	2026-11-26 20:58:12	2026-11-26 20:58:12	2026-11-26 20:58:12
604	107	30	28	fcm	failed	no_device_token	2026-11-26 20:58:12	2026-11-26 20:58:12	2026-11-26 20:58:12
605	107	31	28	fcm	sent	\N	2026-11-26 20:58:18	2026-11-26 20:58:18	2026-11-26 20:58:18
606	107	32	28	fcm	failed	no_device_token	2026-11-26 20:58:18	2026-11-26 20:58:18	2026-11-26 20:58:18
607	120	31	29	fcm	failed	fcm_send_failed	2026-11-26 21:10:46	2026-11-26 21:10:46	2026-11-26 21:10:46
608	127	31	29	fcm	failed	no_device_token	2026-11-26 21:11:16	2026-11-26 21:11:16	2026-11-26 21:11:16
609	127	32	29	fcm	sent	\N	2026-11-26 21:11:22	2026-11-26 21:11:22	2026-11-26 21:11:22
610	126	18	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
611	126	19	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
612	126	20	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
613	126	27	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
614	126	21	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
615	126	22	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
616	126	23	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
617	126	24	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
618	126	25	28	fcm	failed	no_device_token	2026-11-26 21:17:15	2026-11-26 21:17:15	2026-11-26 21:17:15
619	126	4	28	fcm	sent	\N	2026-11-26 21:17:26	2026-11-26 21:17:26	2026-11-26 21:17:26
620	126	26	28	fcm	failed	no_device_token	2026-11-26 21:17:26	2026-11-26 21:17:26	2026-11-26 21:17:26
621	126	28	28	fcm	failed	no_device_token	2026-11-26 21:17:26	2026-11-26 21:17:26	2026-11-26 21:17:26
622	126	29	28	fcm	failed	no_device_token	2026-11-26 21:17:26	2026-11-26 21:17:26	2026-11-26 21:17:26
623	126	30	28	fcm	failed	no_device_token	2026-11-26 21:17:26	2026-11-26 21:17:26	2026-11-26 21:17:26
624	126	31	28	fcm	failed	no_device_token	2026-11-26 21:17:27	2026-11-26 21:17:27	2026-11-26 21:17:27
625	126	32	28	fcm	sent	\N	2026-11-26 21:17:38	2026-11-26 21:17:38	2026-11-26 21:17:38
626	127	31	29	fcm	failed	no_device_token	2026-11-26 21:22:06	2026-11-26 21:22:06	2026-11-26 21:22:06
627	127	32	29	fcm	sent	\N	2026-11-26 21:22:12	2026-11-26 21:22:12	2026-11-26 21:22:12
628	124	31	29	fcm	failed	no_device_token	2026-11-26 21:22:24	2026-11-26 21:22:24	2026-11-26 21:22:24
629	128	31	29	fcm	failed	no_device_token	2026-11-26 21:23:33	2026-11-26 21:23:33	2026-11-26 21:23:33
630	128	32	29	fcm	sent	\N	2026-11-26 21:23:39	2026-11-26 21:23:39	2026-11-26 21:23:39
631	129	31	28	fcm	failed	no_device_token	2026-11-26 21:32:08	2026-11-26 21:32:08	2026-11-26 21:32:08
632	129	32	28	fcm	sent	\N	2026-11-26 21:32:13	2026-11-26 21:32:13	2026-11-26 21:32:13
633	130	18	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
634	130	19	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
635	130	20	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
636	130	27	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
637	130	21	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
638	130	22	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
639	130	23	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
640	130	24	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
641	130	25	28	fcm	failed	no_device_token	2026-11-26 21:32:44	2026-11-26 21:32:44	2026-11-26 21:32:44
642	130	4	28	fcm	sent	\N	2026-11-26 21:32:55	2026-11-26 21:32:55	2026-11-26 21:32:55
643	130	26	28	fcm	failed	no_device_token	2026-11-26 21:32:55	2026-11-26 21:32:55	2026-11-26 21:32:55
644	130	28	28	fcm	failed	no_device_token	2026-11-26 21:32:55	2026-11-26 21:32:55	2026-11-26 21:32:55
645	130	29	28	fcm	failed	no_device_token	2026-11-26 21:32:56	2026-11-26 21:32:56	2026-11-26 21:32:56
646	130	30	28	fcm	failed	no_device_token	2026-11-26 21:32:56	2026-11-26 21:32:56	2026-11-26 21:32:56
647	130	31	28	fcm	failed	no_device_token	2026-11-26 21:32:56	2026-11-26 21:32:56	2026-11-26 21:32:56
648	130	32	28	fcm	sent	\N	2026-11-26 21:33:01	2026-11-26 21:33:01	2026-11-26 21:33:01
649	131	31	28	fcm	failed	no_device_token	2026-11-26 21:34:23	2026-11-26 21:34:23	2026-11-26 21:34:23
650	131	32	28	fcm	sent	\N	2026-11-26 21:34:29	2026-11-26 21:34:29	2026-11-26 21:34:29
651	132	31	29	fcm	sent	\N	2026-11-26 21:47:20	2026-11-26 21:47:20	2026-11-26 21:47:20
652	132	32	29	fcm	sent	\N	2026-11-26 21:47:25	2026-11-26 21:47:25	2026-11-26 21:47:25
653	133	31	29	fcm	sent	\N	2026-11-26 21:51:41	2026-11-26 21:51:41	2026-11-26 21:51:41
654	133	32	29	fcm	sent	\N	2026-11-26 21:51:47	2026-11-26 21:51:47	2026-11-26 21:51:47
655	133	31	29	fcm	sent	\N	2026-11-26 22:40:33	2026-11-26 22:40:33	2026-11-26 22:40:33
656	133	32	29	fcm	sent	\N	2026-11-26 22:40:39	2026-11-26 22:40:39	2026-11-26 22:40:39
657	132	31	29	fcm	sent	\N	2026-11-26 22:40:51	2026-11-26 22:40:51	2026-11-26 22:40:51
658	132	32	29	fcm	sent	\N	2026-11-26 22:40:56	2026-11-26 22:40:56	2026-11-26 22:40:56
659	128	31	29	fcm	sent	\N	2026-11-26 22:41:47	2026-11-26 22:41:47	2026-11-26 22:41:47
660	128	32	29	fcm	sent	\N	2026-11-26 22:41:52	2026-11-26 22:41:52	2026-11-26 22:41:52
661	134	31	29	fcm	sent	\N	2026-11-26 22:45:19	2026-11-26 22:45:19	2026-11-26 22:45:19
662	134	32	29	fcm	sent	\N	2026-11-26 22:45:25	2026-11-26 22:45:25	2026-11-26 22:45:25
663	128	31	29	fcm	sent	\N	2026-11-26 22:48:46	2026-11-26 22:48:46	2026-11-26 22:48:46
664	128	32	29	fcm	sent	\N	2026-11-26 22:48:52	2026-11-26 22:48:52	2026-11-26 22:48:52
665	132	31	29	fcm	sent	\N	2026-11-26 22:50:10	2026-11-26 22:50:10	2026-11-26 22:50:10
666	132	32	29	fcm	sent	\N	2026-11-26 22:50:15	2026-11-26 22:50:15	2026-11-26 22:50:15
667	\N	32	\N	fcm	sent	\N	2026-11-26 22:58:22	2026-11-26 22:58:22	2026-11-26 22:58:22
668	135	32	46	fcm	sent	\N	2026-11-26 23:01:07	2026-11-26 23:01:07	2026-11-26 23:01:07
669	134	31	29	fcm	sent	\N	2026-11-26 23:28:23	2026-11-26 23:28:23	2026-11-26 23:28:23
670	134	32	29	fcm	sent	\N	2026-11-26 23:28:34	2026-11-26 23:28:34	2026-11-26 23:28:34
671	134	31	29	fcm	sent	\N	2026-11-27 07:52:37	2026-11-27 07:52:37	2026-11-27 07:52:37
672	134	32	29	fcm	sent	\N	2026-11-27 07:52:42	2026-11-27 07:52:42	2026-11-27 07:52:42
673	133	31	29	fcm	sent	\N	2026-11-27 08:08:54	2026-11-27 08:08:54	2026-11-27 08:08:54
674	133	32	29	fcm	sent	\N	2026-11-27 08:08:59	2026-11-27 08:08:59	2026-11-27 08:08:59
675	132	31	29	fcm	sent	\N	2026-11-27 08:10:18	2026-11-27 08:10:18	2026-11-27 08:10:18
676	132	32	29	fcm	sent	\N	2026-11-27 08:10:23	2026-11-27 08:10:23	2026-11-27 08:10:23
677	131	31	28	fcm	sent	\N	2026-11-27 08:15:18	2026-11-27 08:15:18	2026-11-27 08:15:18
678	131	32	28	fcm	sent	\N	2026-11-27 08:15:24	2026-11-27 08:15:24	2026-11-27 08:15:24
679	130	18	28	fcm	failed	no_device_token	2026-11-27 08:15:24	2026-11-27 08:15:24	2026-11-27 08:15:24
680	130	19	28	fcm	failed	no_device_token	2026-11-27 08:15:24	2026-11-27 08:15:24	2026-11-27 08:15:24
681	130	20	28	fcm	failed	no_device_token	2026-11-27 08:15:24	2026-11-27 08:15:24	2026-11-27 08:15:24
682	130	27	28	fcm	failed	no_device_token	2026-11-27 08:15:24	2026-11-27 08:15:24	2026-11-27 08:15:24
683	130	21	28	fcm	failed	no_device_token	2026-11-27 08:15:24	2026-11-27 08:15:24	2026-11-27 08:15:24
684	130	22	28	fcm	failed	no_device_token	2026-11-27 08:15:24	2026-11-27 08:15:24	2026-11-27 08:15:24
685	130	23	28	fcm	failed	no_device_token	2026-11-27 08:15:25	2026-11-27 08:15:25	2026-11-27 08:15:25
686	130	24	28	fcm	failed	no_device_token	2026-11-27 08:15:25	2026-11-27 08:15:25	2026-11-27 08:15:25
687	130	25	28	fcm	failed	no_device_token	2026-11-27 08:15:25	2026-11-27 08:15:25	2026-11-27 08:15:25
688	130	4	28	fcm	sent	\N	2026-11-27 08:15:36	2026-11-27 08:15:36	2026-11-27 08:15:36
689	130	26	28	fcm	failed	no_device_token	2026-11-27 08:15:36	2026-11-27 08:15:36	2026-11-27 08:15:36
690	130	28	28	fcm	failed	no_device_token	2026-11-27 08:15:36	2026-11-27 08:15:36	2026-11-27 08:15:36
691	130	29	28	fcm	failed	no_device_token	2026-11-27 08:15:36	2026-11-27 08:15:36	2026-11-27 08:15:36
692	130	30	28	fcm	failed	no_device_token	2026-11-27 08:15:36	2026-11-27 08:15:36	2026-11-27 08:15:36
693	130	31	28	fcm	sent	\N	2026-11-27 08:15:42	2026-11-27 08:15:42	2026-11-27 08:15:42
694	130	32	28	fcm	sent	\N	2026-11-27 08:15:48	2026-11-27 08:15:48	2026-11-27 08:15:48
695	136	31	28	fcm	sent	\N	2026-11-27 08:39:11	2026-11-27 08:39:11	2026-11-27 08:39:11
696	136	31	28	fcm	sent	\N	2026-11-27 08:44:26	2026-11-27 08:44:26	2026-11-27 08:44:26
697	137	31	29	fcm	sent	\N	2026-11-27 10:09:15	2026-11-27 10:09:15	2026-11-27 10:09:15
698	137	32	29	fcm	sent	\N	2026-11-27 10:09:21	2026-11-27 10:09:21	2026-11-27 10:09:21
699	137	6	29	fcm	sent	\N	2026-11-27 10:09:33	2026-11-27 10:09:33	2026-11-27 10:09:33
700	138	31	29	fcm	sent	\N	2026-11-27 10:10:51	2026-11-27 10:10:51	2026-11-27 10:10:51
701	138	32	29	fcm	sent	\N	2026-11-27 10:10:57	2026-11-27 10:10:57	2026-11-27 10:10:57
702	138	6	29	fcm	sent	\N	2026-11-27 10:11:08	2026-11-27 10:11:08	2026-11-27 10:11:08
703	139	31	29	fcm	sent	\N	2026-11-27 10:14:08	2026-11-27 10:14:08	2026-11-27 10:14:08
704	139	32	29	fcm	sent	\N	2026-11-27 10:14:14	2026-11-27 10:14:14	2026-11-27 10:14:14
705	139	6	29	fcm	sent	\N	2026-11-27 10:14:25	2026-11-27 10:14:25	2026-11-27 10:14:25
706	137	31	29	fcm	sent	\N	2026-11-27 10:15:37	2026-11-27 10:15:37	2026-11-27 10:15:37
707	137	32	29	fcm	sent	\N	2026-11-27 10:15:43	2026-11-27 10:15:43	2026-11-27 10:15:43
708	137	6	29	fcm	sent	\N	2026-11-27 10:15:54	2026-11-27 10:15:54	2026-11-27 10:15:54
709	140	31	29	fcm	sent	\N	2026-11-27 10:20:40	2026-11-27 10:20:40	2026-11-27 10:20:40
710	140	32	29	fcm	failed	fcm_send_failed	2026-11-27 10:20:46	2026-11-27 10:20:46	2026-11-27 10:20:46
711	140	6	29	fcm	sent	\N	2026-11-27 10:20:58	2026-11-27 10:20:58	2026-11-27 10:20:58
712	141	31	29	fcm	sent	\N	2026-11-27 10:21:13	2026-11-27 10:21:13	2026-11-27 10:21:13
713	141	32	29	fcm	failed	no_device_token	2026-11-27 10:21:13	2026-11-27 10:21:13	2026-11-27 10:21:13
714	141	6	29	fcm	sent	\N	2026-11-27 10:21:24	2026-11-27 10:21:24	2026-11-27 10:21:24
715	142	31	29	fcm	sent	\N	2026-11-27 10:21:39	2026-11-27 10:21:39	2026-11-27 10:21:39
716	142	32	29	fcm	failed	no_device_token	2026-11-27 10:21:39	2026-11-27 10:21:39	2026-11-27 10:21:39
717	142	6	29	fcm	sent	\N	2026-11-27 10:21:51	2026-11-27 10:21:51	2026-11-27 10:21:51
718	143	6	48	fcm	sent	\N	2026-11-27 10:54:26	2026-11-27 10:54:26	2026-11-27 10:54:26
719	144	6	48	fcm	sent	\N	2026-11-27 10:55:14	2026-11-27 10:55:14	2026-11-27 10:55:14
720	145	6	48	fcm	sent	\N	2026-11-27 10:55:35	2026-11-27 10:55:35	2026-11-27 10:55:35
721	146	6	48	fcm	sent	\N	2026-11-27 10:56:34	2026-11-27 10:56:34	2026-11-27 10:56:34
722	147	6	48	fcm	sent	\N	2026-11-27 10:57:46	2026-11-27 10:57:46	2026-11-27 10:57:46
723	148	6	48	fcm	sent	\N	2026-11-27 10:59:01	2026-11-27 10:59:01	2026-11-27 10:59:01
724	149	6	48	fcm	sent	\N	2026-11-27 11:00:45	2026-11-27 11:00:45	2026-11-27 11:00:45
725	150	6	48	fcm	sent	\N	2026-11-27 11:02:21	2026-11-27 11:02:21	2026-11-27 11:02:21
726	150	33	48	fcm	sent	\N	2026-11-27 11:02:26	2026-11-27 11:02:26	2026-11-27 11:02:26
727	151	6	48	fcm	sent	\N	2026-11-27 11:02:56	2026-11-27 11:02:56	2026-11-27 11:02:56
728	151	33	48	fcm	sent	\N	2026-11-27 11:03:01	2026-11-27 11:03:01	2026-11-27 11:03:01
729	152	6	48	fcm	sent	\N	2026-11-27 11:13:03	2026-11-27 11:13:03	2026-11-27 11:13:03
730	152	33	48	fcm	sent	\N	2026-11-27 11:13:08	2026-11-27 11:13:08	2026-11-27 11:13:08
731	153	6	48	fcm	sent	\N	2026-11-27 11:14:14	2026-11-27 11:14:14	2026-11-27 11:14:14
732	153	33	48	fcm	sent	\N	2026-11-27 11:14:20	2026-11-27 11:14:20	2026-11-27 11:14:20
733	154	6	48	fcm	sent	\N	2026-11-27 11:18:26	2026-11-27 11:18:26	2026-11-27 11:18:26
734	154	33	48	fcm	sent	\N	2026-11-27 11:18:32	2026-11-27 11:18:32	2026-11-27 11:18:32
735	155	6	48	fcm	sent	\N	2026-11-27 11:23:41	2026-11-27 11:23:41	2026-11-27 11:23:41
736	155	33	48	fcm	sent	\N	2026-11-27 11:23:47	2026-11-27 11:23:47	2026-11-27 11:23:47
737	155	7	48	fcm	sent	\N	2026-11-27 11:23:58	2026-11-27 11:23:58	2026-11-27 11:23:58
738	155	6	48	fcm	sent	\N	2026-11-27 11:59:35	2026-11-27 11:59:35	2026-11-27 11:59:35
739	155	33	48	fcm	sent	\N	2026-11-27 11:59:40	2026-11-27 11:59:40	2026-11-27 11:59:40
740	155	7	48	fcm	sent	\N	2026-11-27 11:59:52	2026-11-27 11:59:52	2026-11-27 11:59:52
741	143	6	48	fcm	sent	\N	2026-11-27 12:00:31	2026-11-27 12:00:31	2026-11-27 12:00:31
742	144	6	48	fcm	sent	\N	2026-11-27 12:00:40	2026-11-27 12:00:40	2026-11-27 12:00:40
743	145	6	48	fcm	sent	\N	2026-11-27 12:01:04	2026-11-27 12:01:04	2026-11-27 12:01:04
744	156	6	48	fcm	sent	\N	2026-11-27 12:11:03	2026-11-27 12:11:03	2026-11-27 12:11:03
745	156	33	48	fcm	sent	\N	2026-11-27 12:11:08	2026-11-27 12:11:08	2026-11-27 12:11:08
746	156	7	48	fcm	sent	\N	2026-11-27 12:11:26	2026-11-27 12:11:26	2026-11-27 12:11:26
747	143	6	48	fcm	sent	\N	2026-11-27 12:11:50	2026-11-27 12:11:50	2026-11-27 12:11:50
748	144	6	48	fcm	sent	\N	2026-11-27 12:14:19	2026-11-27 12:14:19	2026-11-27 12:14:19
749	145	6	48	fcm	sent	\N	2026-11-27 12:16:04	2026-11-27 12:16:04	2026-11-27 12:16:04
750	157	33	48	fcm	sent	\N	2026-11-27 12:20:25	2026-11-27 12:20:25	2026-11-27 12:20:25
751	158	33	48	fcm	sent	\N	2026-11-27 12:20:45	2026-11-27 12:20:45	2026-11-27 12:20:45
752	159	33	48	fcm	sent	\N	2026-11-27 12:21:30	2026-11-27 12:21:30	2026-11-27 12:21:30
753	160	7	48	fcm	sent	\N	2026-11-27 12:23:57	2026-11-27 12:23:57	2026-11-27 12:23:57
754	161	7	48	fcm	sent	\N	2026-11-27 12:24:42	2026-11-27 12:24:42	2026-11-27 12:24:42
755	\N	7	\N	fcm	sent	\N	2026-11-27 12:26:00	2026-11-27 12:26:00	2026-11-27 12:26:00
756	162	7	48	fcm	sent	\N	2026-11-27 12:26:51	2026-11-27 12:26:51	2026-11-27 12:26:51
757	163	6	48	fcm	sent	\N	2026-11-27 12:28:48	2026-11-27 12:28:48	2026-11-27 12:28:48
758	163	33	48	fcm	sent	\N	2026-11-27 12:28:54	2026-11-27 12:28:54	2026-11-27 12:28:54
759	163	7	48	fcm	sent	\N	2026-11-27 12:29:05	2026-11-27 12:29:05	2026-11-27 12:29:05
760	164	6	48	fcm	sent	\N	2026-11-27 12:29:16	2026-11-27 12:29:16	2026-11-27 12:29:16
761	164	33	48	fcm	sent	\N	2026-11-27 12:29:22	2026-11-27 12:29:22	2026-11-27 12:29:22
762	164	7	48	fcm	sent	\N	2026-11-27 12:29:33	2026-11-27 12:29:33	2026-11-27 12:29:33
763	165	6	48	fcm	sent	\N	2026-11-27 12:31:12	2026-11-27 12:31:12	2026-11-27 12:31:12
764	165	33	48	fcm	sent	\N	2026-11-27 12:31:18	2026-11-27 12:31:18	2026-11-27 12:31:18
765	165	7	48	fcm	sent	\N	2026-11-27 12:31:29	2026-11-27 12:31:29	2026-11-27 12:31:29
766	166	6	48	fcm	sent	\N	2026-11-27 12:31:49	2026-11-27 12:31:49	2026-11-27 12:31:49
767	167	6	48	fcm	sent	\N	2026-11-27 12:32:13	2026-11-27 12:32:13	2026-11-27 12:32:13
768	167	33	48	fcm	sent	\N	2026-11-27 12:32:18	2026-11-27 12:32:18	2026-11-27 12:32:18
769	167	7	48	fcm	sent	\N	2026-11-27 12:32:30	2026-11-27 12:32:30	2026-11-27 12:32:30
770	168	6	48	fcm	sent	\N	2026-11-27 12:32:41	2026-11-27 12:32:41	2026-11-27 12:32:41
771	168	33	48	fcm	sent	\N	2026-11-27 12:32:46	2026-11-27 12:32:46	2026-11-27 12:32:46
772	168	7	48	fcm	sent	\N	2026-11-27 12:32:57	2026-11-27 12:32:57	2026-11-27 12:32:57
773	169	6	48	fcm	sent	\N	2026-11-27 12:33:09	2026-11-27 12:33:09	2026-11-27 12:33:09
774	169	33	48	fcm	sent	\N	2026-11-27 12:33:14	2026-11-27 12:33:14	2026-11-27 12:33:14
775	169	7	48	fcm	sent	\N	2026-11-27 12:33:26	2026-11-27 12:33:26	2026-11-27 12:33:26
776	170	6	48	fcm	sent	\N	2026-11-27 12:35:53	2026-11-27 12:35:53	2026-11-27 12:35:53
777	170	33	48	fcm	sent	\N	2026-11-27 12:35:58	2026-11-27 12:35:58	2026-11-27 12:35:58
778	170	7	48	fcm	sent	\N	2026-11-27 12:36:10	2026-11-27 12:36:10	2026-11-27 12:36:10
779	171	6	48	fcm	sent	\N	2026-11-27 12:37:49	2026-11-27 12:37:49	2026-11-27 12:37:49
780	172	33	48	fcm	sent	\N	2026-11-27 12:38:09	2026-11-27 12:38:09	2026-11-27 12:38:09
781	173	6	48	fcm	sent	\N	2026-11-27 12:39:00	2026-11-27 12:39:00	2026-11-27 12:39:00
782	173	33	48	fcm	sent	\N	2026-11-27 12:39:06	2026-11-27 12:39:06	2026-11-27 12:39:06
783	173	7	48	fcm	sent	\N	2026-11-27 12:39:17	2026-11-27 12:39:17	2026-11-27 12:39:17
784	174	6	48	fcm	sent	\N	2026-11-27 14:17:50	2026-11-27 14:17:50	2026-11-27 14:17:50
785	174	33	48	fcm	sent	\N	2026-11-27 14:17:56	2026-11-27 14:17:56	2026-11-27 14:17:56
786	174	7	48	fcm	sent	\N	2026-11-27 14:18:08	2026-11-27 14:18:08	2026-11-27 14:18:08
819	174	6	48	fcm	sent	\N	2026-11-27 18:26:13	2026-11-27 18:26:13	2026-11-27 18:26:13
820	174	33	48	fcm	sent	\N	2026-11-27 18:26:19	2026-11-27 18:26:19	2026-11-27 18:26:19
821	174	7	48	fcm	sent	\N	2026-11-27 18:26:30	2026-11-27 18:26:30	2026-11-27 18:26:30
822	175	31	29	fcm	sent	\N	2026-11-27 22:45:25	2026-11-27 22:45:25	2026-11-27 22:45:25
823	175	32	29	fcm	failed	no_device_token	2026-11-27 22:45:25	2026-11-27 22:45:25	2026-11-27 22:45:25
824	175	6	29	fcm	sent	\N	2026-11-27 22:45:36	2026-11-27 22:45:36	2026-11-27 22:45:36
825	176	32	29	fcm	failed	no_device_token	2026-11-27 22:46:00	2026-11-27 22:46:00	2026-11-27 22:46:00
826	176	6	29	fcm	sent	\N	2026-11-27 22:46:11	2026-11-27 22:46:11	2026-11-27 22:46:11
827	177	31	50	fcm	sent	\N	2026-11-28 00:48:32	2026-11-28 00:48:32	2026-11-28 00:48:32
828	177	35	50	fcm	failed	no_device_token	2026-11-28 00:48:32	2026-11-28 00:48:32	2026-11-28 00:48:32
829	178	31	50	fcm	sent	\N	2026-11-28 00:53:57	2026-11-28 00:53:57	2026-11-28 00:53:57
830	178	35	50	fcm	failed	no_device_token	2026-11-28 00:53:57	2026-11-28 00:53:57	2026-11-28 00:53:57
831	179	31	50	fcm	sent	\N	2026-11-28 00:57:15	2026-11-28 00:57:15	2026-11-28 00:57:15
832	179	35	50	fcm	failed	no_device_token	2026-11-28 00:57:15	2026-11-28 00:57:15	2026-11-28 00:57:15
833	177	31	50	fcm	failed	no_device_token	2026-11-28 01:13:51	2026-11-28 01:13:51	2026-11-28 01:13:51
834	177	35	50	fcm	failed	no_device_token	2026-11-28 01:13:51	2026-11-28 01:13:51	2026-11-28 01:13:51
835	180	31	50	fcm	failed	no_device_token	2026-11-28 01:15:18	2026-11-28 01:15:18	2026-11-28 01:15:18
836	180	35	50	fcm	failed	no_device_token	2026-11-28 01:15:18	2026-11-28 01:15:18	2026-11-28 01:15:18
837	180	1	50	fcm	sent	\N	2026-11-28 01:15:51	2026-11-28 01:15:51	2026-11-28 01:15:51
838	181	31	50	fcm	failed	no_device_token	2026-11-28 01:16:27	2026-11-28 01:16:27	2026-11-28 01:16:27
839	181	35	50	fcm	failed	no_device_token	2026-11-28 01:16:27	2026-11-28 01:16:27	2026-11-28 01:16:27
840	181	1	50	fcm	sent	\N	2026-11-28 01:16:33	2026-11-28 01:16:33	2026-11-28 01:16:33
841	182	31	50	fcm	failed	no_device_token	2026-11-28 01:17:24	2026-11-28 01:17:24	2026-11-28 01:17:24
842	182	35	50	fcm	failed	no_device_token	2026-11-28 01:17:24	2026-11-28 01:17:24	2026-11-28 01:17:24
843	182	1	50	fcm	sent	\N	2026-11-28 01:17:30	2026-11-28 01:17:30	2026-11-28 01:17:30
844	183	31	50	fcm	failed	no_device_token	2026-11-28 01:22:40	2026-11-28 01:22:40	2026-11-28 01:22:40
845	183	35	50	fcm	failed	no_device_token	2026-11-28 01:22:40	2026-11-28 01:22:40	2026-11-28 01:22:40
846	183	1	50	fcm	sent	\N	2026-11-28 01:22:46	2026-11-28 01:22:46	2026-11-28 01:22:46
847	184	31	50	fcm	failed	no_device_token	2026-11-28 01:23:10	2026-11-28 01:23:10	2026-11-28 01:23:10
848	184	35	50	fcm	failed	no_device_token	2026-11-28 01:23:10	2026-11-28 01:23:10	2026-11-28 01:23:10
849	184	1	50	fcm	sent	\N	2026-11-28 01:23:16	2026-11-28 01:23:16	2026-11-28 01:23:16
850	180	31	50	fcm	failed	no_device_token	2026-11-28 01:25:43	2026-11-28 01:25:43	2026-11-28 01:25:43
851	180	35	50	fcm	failed	no_device_token	2026-11-28 01:25:43	2026-11-28 01:25:43	2026-11-28 01:25:43
852	180	1	50	fcm	sent	\N	2026-11-28 01:25:49	2026-11-28 01:25:49	2026-11-28 01:25:49
853	185	31	50	fcm	failed	no_device_token	2026-11-28 01:26:10	2026-11-28 01:26:10	2026-11-28 01:26:10
854	185	35	50	fcm	failed	no_device_token	2026-11-28 01:26:10	2026-11-28 01:26:10	2026-11-28 01:26:10
855	185	1	50	fcm	sent	\N	2026-11-28 01:26:16	2026-11-28 01:26:16	2026-11-28 01:26:16
856	182	31	50	fcm	failed	no_device_token	2026-11-28 01:28:37	2026-11-28 01:28:37	2026-11-28 01:28:37
857	182	35	50	fcm	failed	no_device_token	2026-11-28 01:28:37	2026-11-28 01:28:37	2026-11-28 01:28:37
858	182	1	50	fcm	failed	fcm_send_failed	2026-11-28 01:28:43	2026-11-28 01:28:43	2026-11-28 01:28:43
859	186	31	50	fcm	failed	no_device_token	2026-11-28 10:06:29	2026-11-28 10:06:29	2026-11-28 10:06:29
860	186	35	50	fcm	failed	no_device_token	2026-11-28 10:06:29	2026-11-28 10:06:29	2026-11-28 10:06:29
861	186	1	50	fcm	sent	\N	2026-11-28 10:06:41	2026-11-28 10:06:41	2026-11-28 10:06:41
862	\N	1	\N	fcm	sent	\N	2026-11-28 10:30:49	2026-11-28 10:30:49	2026-11-28 10:30:49
863	\N	1	\N	fcm	sent	\N	2026-11-28 10:32:31	2026-11-28 10:32:31	2026-11-28 10:32:31
864	\N	1	\N	fcm	sent	\N	2026-11-28 10:33:06	2026-11-28 10:33:06	2026-11-28 10:33:06
865	\N	1	\N	fcm	sent	\N	2026-11-28 11:40:52	2026-11-28 11:40:52	2026-11-28 11:40:52
866	\N	1	\N	fcm	sent	\N	2026-11-28 11:41:21	2026-11-28 11:41:21	2026-11-28 11:41:21
867	\N	1	\N	fcm	sent	\N	2026-11-28 11:41:27	2026-11-28 11:41:27	2026-11-28 11:41:27
868	187	18	28	fcm	failed	no_device_token	2026-11-28 12:20:41	2026-11-28 12:20:41	2026-11-28 12:20:41
869	187	19	28	fcm	failed	no_device_token	2026-11-28 12:20:41	2026-11-28 12:20:41	2026-11-28 12:20:41
870	187	20	28	fcm	failed	no_device_token	2026-11-28 12:20:42	2026-11-28 12:20:42	2026-11-28 12:20:42
871	187	27	28	fcm	failed	no_device_token	2026-11-28 12:20:42	2026-11-28 12:20:42	2026-11-28 12:20:42
872	187	21	28	fcm	failed	no_device_token	2026-11-28 12:20:42	2026-11-28 12:20:42	2026-11-28 12:20:42
873	187	22	28	fcm	failed	no_device_token	2026-11-28 12:20:42	2026-11-28 12:20:42	2026-11-28 12:20:42
874	187	23	28	fcm	failed	no_device_token	2026-11-28 12:20:42	2026-11-28 12:20:42	2026-11-28 12:20:42
875	187	24	28	fcm	failed	no_device_token	2026-11-28 12:20:42	2026-11-28 12:20:42	2026-11-28 12:20:42
876	187	25	28	fcm	failed	no_device_token	2026-11-28 12:20:42	2026-11-28 12:20:42	2026-11-28 12:20:42
877	187	4	28	fcm	sent	\N	2026-11-28 12:20:54	2026-11-28 12:20:54	2026-11-28 12:20:54
878	187	26	28	fcm	failed	no_device_token	2026-11-28 12:20:54	2026-11-28 12:20:54	2026-11-28 12:20:54
879	187	28	28	fcm	failed	no_device_token	2026-11-28 12:20:54	2026-11-28 12:20:54	2026-11-28 12:20:54
880	187	29	28	fcm	failed	no_device_token	2026-11-28 12:20:54	2026-11-28 12:20:54	2026-11-28 12:20:54
881	187	30	28	fcm	failed	no_device_token	2026-11-28 12:20:54	2026-11-28 12:20:54	2026-11-28 12:20:54
882	187	1	28	fcm	sent	\N	2026-11-28 12:21:00	2026-11-28 12:21:00	2026-11-28 12:21:00
883	187	31	28	fcm	failed	no_device_token	2026-11-28 12:21:00	2026-11-28 12:21:00	2026-11-28 12:21:00
884	187	32	28	fcm	failed	no_device_token	2026-11-28 12:21:00	2026-11-28 12:21:00	2026-11-28 12:21:00
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.notifications (id, notifiable_type, notifiable_id, type, title, body, data, read_at, created_at, updated_at) FROM stdin;
1	App\\Models\\Client	2	campaign	Campagne SMS	uwjwjhdu	{"campaign_id":5}	\N	2026-08-29 19:44:12	2026-08-29 19:44:12
471	App\\Models\\Client	33	campaign	Hélène tresse	ooooo — kkkkk	{"campaign_id":118,"campaign_type":"reminder","restaurant_name":"H\\u00e9l\\u00e8ne tresse","card_id":"40"}	\N	2026-11-26 18:51:20	2026-11-26 18:51:20
3	App\\Models\\Client	2	campaign	Campagne SMS	Aaaaaa	{"campaign_id":6}	\N	2026-08-29 19:45:02	2026-08-29 19:45:02
5	App\\Models\\Client	2	campaign	Campagne SMS	oooo	{"campaign_id":8}	\N	2026-08-29 19:55:18	2026-08-29 19:55:18
6	App\\Models\\Client	1	campaign	Campagne SMS	oooo	{"campaign_id":8}	2026-08-29 23:44:31	2026-08-29 19:55:24	2026-08-29 23:44:31
4	App\\Models\\Client	1	campaign	Campagne SMS	Bbbbbb	{"campaign_id":7}	2026-08-29 23:48:03	2026-08-29 19:45:23	2026-08-29 23:48:03
7	App\\Models\\Client	2	campaign	Campagne SMS	ezzz	{"campaign_id":10}	\N	2026-08-29 23:52:59	2026-08-29 23:52:59
2	App\\Models\\Client	1	campaign	Campagne SMS	uwjwjhdu	{"campaign_id":5}	2026-08-29 23:53:32	2026-08-29 19:44:23	2026-08-29 23:53:32
40	App\\Models\\Client	2	campaign	Campagne SMS	ezzz	{"campaign_id":10}	\N	2026-08-29 23:56:18	2026-08-29 23:56:18
41	App\\Models\\Client	1	campaign	Campagne SMS	ezzz	{"campaign_id":10}	2026-08-31 23:17:16	2026-08-29 23:56:18	2026-08-31 23:17:16
8	App\\Models\\Client	1	campaign	Campagne SMS	ezzz	{"campaign_id":10}	2026-08-31 23:17:19	2026-08-29 23:53:00	2026-08-31 23:17:19
42	App\\Models\\Client	1	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : 1 café offert	{"reward_id":3}	\N	2026-08-31 23:25:30	2026-08-31 23:25:30
43	App\\Models\\Client	1	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : 1 café offert	{"reward_id":4}	2026-08-31 23:38:27	2026-08-31 23:29:04	2026-08-31 23:38:27
44	App\\Models\\Client	2	campaign	Campagne SMS	aaaaaa	{"campaign_id":11}	\N	2026-08-31 23:47:55	2026-08-31 23:47:55
45	App\\Models\\Client	1	campaign	Campagne SMS	aaaaaa	{"campaign_id":11}	\N	2026-08-31 23:47:55	2026-08-31 23:47:55
46	App\\Models\\Client	2	campaign	Campagne SMS	récompense proche	{"campaign_id":12}	\N	2026-09-01 00:01:45	2026-09-01 00:01:45
47	App\\Models\\Client	1	campaign	Campagne SMS	récompense proche	{"campaign_id":12}	\N	2026-09-01 00:01:45	2026-09-01 00:01:45
49	App\\Models\\Restaurant	2	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	\N	2026-09-01 16:22:18	2026-09-01 16:22:18
50	App\\Models\\Restaurant	11	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	\N	2026-09-01 16:25:12	2026-09-01 16:25:12
52	App\\Models\\Restaurant	12	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	\N	2026-09-01 16:30:56	2026-09-01 16:30:56
55	App\\Models\\Restaurant	13	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	\N	2026-09-01 16:34:34	2026-09-01 16:34:34
58	App\\Models\\Restaurant	14	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	\N	2026-09-01 16:42:50	2026-09-01 16:42:50
61	App\\Models\\Restaurant	15	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	\N	2026-09-01 16:49:39	2026-09-01 16:49:39
65	App\\Models\\Client	4	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : 1 Dessert Gratuit	{"reward_id":10}	2026-09-01 22:35:27	2026-09-01 16:52:39	2026-09-01 22:35:27
66	App\\Models\\Restaurant	15	merchant_new_client	Nouveau client 👋	Atilio a rejoint votre programme de fidélité.	[]	\N	2026-09-01 22:42:44	2026-09-01 22:42:44
68	App\\Models\\Client	6	campaign	Campagne SMS	Promotion spéciale 🥳💥	{"campaign_id":14}	2026-09-01 22:49:43	2026-09-01 22:49:15	2026-09-01 22:49:43
64	App\\Models\\Client	4	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : 1 café offert	{"reward_id":9}	2026-09-02 04:37:02	2026-09-01 16:52:33	2026-09-02 04:37:02
63	App\\Models\\Client	4	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : Bon d'achat de 2 000 FCFA	{"reward_id":8}	2026-09-02 04:37:10	2026-09-01 16:52:28	2026-09-02 04:37:10
62	App\\Models\\Client	4	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : Bon d'achat de 2 000 FCFA	{"reward_id":7}	2026-09-02 04:37:12	2026-09-01 16:49:50	2026-09-02 04:37:12
51	App\\Models\\Client	4	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : Bon d'achat de 2 000 FCFA	{"reward_id":5}	2026-09-02 04:37:15	2026-09-01 16:28:39	2026-09-02 04:37:15
53	App\\Models\\Client	4	cashback_received	Cashback reçu 💰	1 500 FCFA de cashback crédités chez 7Sp🌶ce.	{"card_id":9}	2026-09-02 04:37:15	2026-09-01 16:31:39	2026-09-02 04:37:15
54	App\\Models\\Client	4	cashback_received	Cashback reçu 💰	878 FCFA de cashback crédités chez 7Sp🌶ce.	{"card_id":9}	2026-09-02 04:37:15	2026-09-01 16:32:23	2026-09-02 04:37:15
56	App\\Models\\Client	4	cashback_received	Cashback reçu 💰	400 FCFA de cashback crédités chez Ets AKIF 🫠.	{"card_id":10}	2026-09-02 04:37:15	2026-09-01 16:39:30	2026-09-02 04:37:15
57	App\\Models\\Client	4	cashback_received	Cashback reçu 💰	400 FCFA de cashback crédités chez Ets AKIF 🫠.	{"card_id":10}	2026-09-02 04:37:15	2026-09-01 16:39:51	2026-09-02 04:37:15
60	App\\Models\\Client	4	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : 1 Parfum gratuit	{"reward_id":6}	2026-09-02 04:37:15	2026-09-01 16:45:43	2026-09-02 04:37:15
69	App\\Models\\Client	4	points_removed	Points retirés	100 point(s) retirés chez Bio Hôtel.	{"card_id":8,"value":100}	2026-09-02 05:09:51	2026-09-02 05:01:52	2026-09-02 05:09:51
70	App\\Models\\Client	4	campaign	Campagne SMS	aaaaa	{"campaign_id":15}	2026-09-02 06:15:03	2026-09-02 06:11:34	2026-09-02 06:15:03
71	App\\Models\\Client	4	campaign	-20% sur les Burgers	profitez au max	{"campaign_id":16,"campaign_type":"promotion"}	2026-09-02 07:05:10	2026-09-02 06:58:58	2026-09-02 07:05:10
72	App\\Models\\Client	4	campaign	Vous nous manquez	on vous attends	{"campaign_id":17,"campaign_type":"reminder"}	2026-09-02 07:09:40	2026-09-02 07:09:14	2026-09-02 07:09:40
75	App\\Models\\Client	4	campaign	Plus qu'un tampon	plus proche	{"campaign_id":20,"campaign_type":"progress"}	2026-09-02 11:52:59	2026-09-02 11:52:27	2026-09-02 11:52:59
77	App\\Models\\Client	2	campaign	aaaa	aaa	{"campaign_id":22,"campaign_type":"promotion","image_url":"http:\\/\\/localhost\\/storage\\/campaigns\\/iKbrjxUzMMywswGKgo7eFBmRPOuxWUBHKmUMq4Ij.jpg"}	\N	2026-09-02 12:28:58	2026-09-02 12:28:58
74	App\\Models\\Client	4	campaign	aaaaa	bbbbbbb	{"campaign_id":19,"campaign_type":"promotion","image_url":"http:\\/\\/localhost\\/storage\\/campaigns\\/d83d6gjGXHVOEGzz6vLWzEvCmU3Hw7So0FqxULBf.jpg"}	2026-09-02 12:31:28	2026-09-02 07:11:30	2026-09-02 12:31:28
48	App\\Models\\Restaurant	1	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	2026-09-12 01:30:40	2026-09-01 16:20:09	2026-09-12 01:30:40
73	App\\Models\\Client	4	campaign	Votre avis compte	comment ?	{"campaign_id":18,"campaign_type":"review"}	2026-09-20 13:41:34	2026-09-02 07:10:25	2026-09-20 13:41:34
78	App\\Models\\Client	1	campaign	aaaa	aaa	{"campaign_id":22,"campaign_type":"promotion","image_url":"http:\\/\\/localhost\\/storage\\/campaigns\\/iKbrjxUzMMywswGKgo7eFBmRPOuxWUBHKmUMq4Ij.jpg"}	\N	2026-09-02 12:28:58	2026-09-02 12:28:58
80	App\\Models\\Client	2	campaign	vous nous manquez	bbbb	{"campaign_id":23,"campaign_type":"reminder"}	\N	2026-09-02 12:29:36	2026-09-02 12:29:36
81	App\\Models\\Client	1	campaign	vous nous manquez	bbbb	{"campaign_id":23,"campaign_type":"reminder"}	\N	2026-09-02 12:29:36	2026-09-02 12:29:36
83	App\\Models\\Client	2	campaign	votre avis compte	aaaaa	{"campaign_id":24,"campaign_type":"review"}	\N	2026-09-02 12:30:02	2026-09-02 12:30:02
84	App\\Models\\Client	1	campaign	votre avis compte	aaaaa	{"campaign_id":24,"campaign_type":"review"}	\N	2026-09-02 12:30:02	2026-09-02 12:30:02
86	App\\Models\\Client	2	campaign	aaaa	bbbb	{"campaign_id":25,"campaign_type":"referral"}	\N	2026-09-02 12:30:17	2026-09-02 12:30:17
87	App\\Models\\Client	1	campaign	aaaa	bbbb	{"campaign_id":25,"campaign_type":"referral"}	\N	2026-09-02 12:30:17	2026-09-02 12:30:17
88	App\\Models\\Client	4	campaign	aaaa	bbbb	{"campaign_id":25,"campaign_type":"referral"}	2026-09-02 12:30:45	2026-09-02 12:30:17	2026-09-02 12:30:45
85	App\\Models\\Client	4	campaign	votre avis compte	aaaaa	{"campaign_id":24,"campaign_type":"review"}	2026-09-02 12:31:08	2026-09-02 12:30:02	2026-09-02 12:31:08
82	App\\Models\\Client	4	campaign	vous nous manquez	bbbb	{"campaign_id":23,"campaign_type":"reminder"}	2026-09-02 12:31:15	2026-09-02 12:29:36	2026-09-02 12:31:15
79	App\\Models\\Client	4	campaign	aaaa	aaa	{"campaign_id":22,"campaign_type":"promotion","image_url":"http:\\/\\/localhost\\/storage\\/campaigns\\/iKbrjxUzMMywswGKgo7eFBmRPOuxWUBHKmUMq4Ij.jpg"}	2026-09-02 12:31:18	2026-09-02 12:28:58	2026-09-02 12:31:18
76	App\\Models\\Client	4	campaign	aaaa	aaaa	{"campaign_id":21,"campaign_type":"promotion","image_url":"http:\\/\\/localhost\\/storage\\/campaigns\\/dVSrfvDTi6HLek5gzMfU1ORu9AcvwIEr3U9MFKWz.jpg"}	2026-09-02 12:31:24	2026-09-02 11:58:33	2026-09-02 12:31:24
89	App\\Models\\Client	2	campaign	votre avis compte	aaaaa	{"campaign_id":24,"campaign_type":"review","card_id":"4"}	\N	2026-09-02 13:19:33	2026-09-02 13:19:33
90	App\\Models\\Client	1	campaign	votre avis compte	aaaaa	{"campaign_id":24,"campaign_type":"review","card_id":"1"}	\N	2026-09-02 13:19:33	2026-09-02 13:19:33
91	App\\Models\\Client	4	campaign	votre avis compte	aaaaa	{"campaign_id":24,"campaign_type":"review","card_id":"6"}	2026-09-02 14:17:17	2026-09-02 13:19:33	2026-09-02 14:17:17
92	App\\Models\\Client	2	campaign	aaaa	bbb	{"campaign_id":26,"campaign_type":"promotion","image_url":"http:\\/\\/localhost\\/storage\\/campaigns\\/cE6rSBotsIgsMXvWCpi9zwDUg1ILhw0OwQoupR7r.jpg","card_id":"4"}	\N	2026-09-02 21:28:48	2026-09-02 21:28:48
93	App\\Models\\Client	1	campaign	aaaa	bbb	{"campaign_id":26,"campaign_type":"promotion","image_url":"http:\\/\\/localhost\\/storage\\/campaigns\\/cE6rSBotsIgsMXvWCpi9zwDUg1ILhw0OwQoupR7r.jpg","card_id":"1"}	\N	2026-09-02 21:28:48	2026-09-02 21:28:48
94	App\\Models\\Client	4	campaign	aaaa	bbb	{"campaign_id":26,"campaign_type":"promotion","image_url":"http:\\/\\/localhost\\/storage\\/campaigns\\/cE6rSBotsIgsMXvWCpi9zwDUg1ILhw0OwQoupR7r.jpg","card_id":"6"}	2026-09-02 21:32:42	2026-09-02 21:28:48	2026-09-02 21:32:42
95	App\\Models\\Client	2	campaign	vous nous manquez	aaaa	{"campaign_id":27,"campaign_type":"reminder","card_id":"4"}	\N	2026-09-02 21:36:00	2026-09-02 21:36:00
96	App\\Models\\Client	1	campaign	vous nous manquez	aaaa	{"campaign_id":27,"campaign_type":"reminder","card_id":"1"}	\N	2026-09-02 21:36:00	2026-09-02 21:36:00
98	App\\Models\\Client	2	campaign	Votre Avis compte	votre appréciation	{"campaign_id":28,"campaign_type":"review","card_id":"4"}	\N	2026-09-02 21:36:47	2026-09-02 21:36:47
99	App\\Models\\Client	1	campaign	Votre Avis compte	votre appréciation	{"campaign_id":28,"campaign_type":"review","card_id":"1"}	\N	2026-09-02 21:36:47	2026-09-02 21:36:47
101	App\\Models\\Client	2	campaign	aaa	bbb	{"campaign_id":30,"campaign_type":"progress","card_id":"4"}	\N	2026-09-02 21:38:41	2026-09-02 21:38:41
102	App\\Models\\Client	1	campaign	aaa	bbb	{"campaign_id":30,"campaign_type":"progress","card_id":"1"}	\N	2026-09-02 21:38:41	2026-09-02 21:38:41
100	App\\Models\\Client	4	campaign	Votre Avis compte	votre appréciation	{"campaign_id":28,"campaign_type":"review","card_id":"6"}	2026-09-02 21:39:12	2026-09-02 21:36:47	2026-09-02 21:39:12
97	App\\Models\\Client	4	campaign	vous nous manquez	aaaa	{"campaign_id":27,"campaign_type":"reminder","card_id":"6"}	2026-09-02 21:39:15	2026-09-02 21:36:00	2026-09-02 21:39:15
103	App\\Models\\Client	4	campaign	aaa	bbb	{"campaign_id":30,"campaign_type":"progress","card_id":"6"}	2026-09-02 21:39:17	2026-09-02 21:38:41	2026-09-02 21:39:17
104	App\\Models\\Client	2	campaign	aaaa	bbb	{"campaign_id":32,"campaign_type":"cashback","card_id":"4"}	\N	2026-09-02 21:44:14	2026-09-02 21:44:14
105	App\\Models\\Client	1	campaign	aaaa	bbb	{"campaign_id":32,"campaign_type":"cashback","card_id":"1"}	\N	2026-09-02 21:44:14	2026-09-02 21:44:14
107	App\\Models\\Client	2	campaign	Papiro	aaa — bbbb	{"campaign_id":33,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 21:47:23	2026-09-02 21:47:23
108	App\\Models\\Client	1	campaign	Papiro	aaa — bbbb	{"campaign_id":33,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-02 21:47:23	2026-09-02 21:47:23
109	App\\Models\\Client	4	campaign	Papiro	aaa — bbbb	{"campaign_id":33,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"6"}	2026-09-02 21:47:48	2026-09-02 21:47:23	2026-09-02 21:47:48
110	App\\Models\\Client	2	campaign	Papiro	aaaa — bbbb	{"campaign_id":34,"campaign_type":"announcement","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/1VRLeQRjBQ5bdYi5DEsWTye3Yy2v3v6lC37eNKdw.jpg","card_id":"4"}	\N	2026-09-02 21:49:20	2026-09-02 21:49:20
111	App\\Models\\Client	1	campaign	Papiro	aaaa — bbbb	{"campaign_id":34,"campaign_type":"announcement","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/1VRLeQRjBQ5bdYi5DEsWTye3Yy2v3v6lC37eNKdw.jpg","card_id":"1"}	\N	2026-09-02 21:49:20	2026-09-02 21:49:20
113	App\\Models\\Client	2	campaign	Papiro	aaaaa — vbbh	{"campaign_id":35,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/J9NQlADBqe07tLuPUAMxMm1HjI7IuPd4dNePSUuv.jpg","card_id":"4"}	\N	2026-09-02 21:52:59	2026-09-02 21:52:59
106	App\\Models\\Client	4	campaign	aaaa	bbb	{"campaign_id":32,"campaign_type":"cashback","card_id":"6"}	2026-09-20 13:41:34	2026-09-02 21:44:14	2026-09-20 13:41:34
114	App\\Models\\Client	1	campaign	Papiro	aaaaa — vbbh	{"campaign_id":35,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/J9NQlADBqe07tLuPUAMxMm1HjI7IuPd4dNePSUuv.jpg","card_id":"1"}	\N	2026-09-02 21:52:59	2026-09-02 21:52:59
116	App\\Models\\Client	2	campaign	Papiro	Votre avis compte 😁 — Comment vous allez ?	{"campaign_id":36,"campaign_type":"review","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 21:55:28	2026-09-02 21:55:28
117	App\\Models\\Client	1	campaign	Papiro	Votre avis compte 😁 — Comment vous allez ?	{"campaign_id":36,"campaign_type":"review","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-02 21:55:28	2026-09-02 21:55:28
112	App\\Models\\Client	4	campaign	Papiro	aaaa — bbbb	{"campaign_id":34,"campaign_type":"announcement","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/1VRLeQRjBQ5bdYi5DEsWTye3Yy2v3v6lC37eNKdw.jpg","card_id":"6"}	2026-09-02 21:57:07	2026-09-02 21:49:20	2026-09-02 21:57:07
118	App\\Models\\Client	4	campaign	Papiro	Votre avis compte 😁 — Comment vous allez ?	{"campaign_id":36,"campaign_type":"review","restaurant_name":"Papiro","card_id":"6"}	2026-09-02 21:57:41	2026-09-02 21:55:28	2026-09-02 21:57:41
460	App\\Models\\Client	31	campaign	Afriklub	eeeeee — eeeee	{"campaign_id":111,"campaign_type":"review","restaurant_name":"Afriklub","card_id":"37"}	2026-11-26 16:30:29	2026-11-26 16:28:16	2026-11-26 16:30:29
459	App\\Models\\Client	31	campaign	Afriklub	aaaaa — aaaa	{"campaign_id":110,"campaign_type":"review","restaurant_name":"Afriklub","card_id":"37"}	2026-11-26 16:30:34	2026-11-26 16:28:01	2026-11-26 16:30:34
472	App\\Models\\Client	31	campaign	Bamboo	revenez — aaaa	{"campaign_id":119,"campaign_type":"reminder","restaurant_name":"Bamboo","card_id":"38"}	\N	2026-11-26 19:33:23	2026-11-26 19:33:23
480	App\\Models\\Client	31	campaign	aaqqmmm	Notif program — oooo	{"campaign_id":122,"campaign_type":"promotion","restaurant_name":"aaqqmmm","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aH2ImMQN9eggjUOhGaZ69GZsMCzS6lT8mgHW3AkJ.jpg","card_id":"41"}	\N	2026-11-26 20:26:42	2026-11-26 20:26:42
481	App\\Models\\Client	31	campaign	aaqqmmm	promooo — oooo	{"campaign_id":121,"campaign_type":"promotion","restaurant_name":"aaqqmmm","card_id":"41"}	\N	2026-11-26 20:27:03	2026-11-26 20:27:03
482	App\\Models\\Client	31	campaign	aaqqmmm	notif web — notif	{"campaign_id":123,"campaign_type":"promotion","restaurant_name":"aaqqmmm","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ELWPM2QD6tP1gBQREPjek6CPhYF4va1Olar4DcMT.jpg","card_id":"41"}	\N	2026-11-26 20:37:26	2026-11-26 20:37:26
544	App\\Models\\Client	31	campaign	Bamboo	iiii — hhhhh	{"campaign_id":116,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"38"}	\N	2026-11-26 20:52:18	2026-11-26 20:52:18
126	App\\Models\\Client	2	campaign	Papiro	aaaa — bbb	{"campaign_id":40,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/rv1GEZWNWLmUjh7kHOZahzjCH20OtV8dJb2qO9nr.jpg","card_id":"4"}	\N	2026-09-02 22:32:05	2026-09-02 22:32:05
127	App\\Models\\Client	1	campaign	Papiro	aaaa — bbb	{"campaign_id":40,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/rv1GEZWNWLmUjh7kHOZahzjCH20OtV8dJb2qO9nr.jpg","card_id":"1"}	\N	2026-09-02 22:32:05	2026-09-02 22:32:05
128	App\\Models\\Client	4	campaign	Papiro	aaaa — bbb	{"campaign_id":40,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/rv1GEZWNWLmUjh7kHOZahzjCH20OtV8dJb2qO9nr.jpg","card_id":"6"}	2026-09-02 22:32:45	2026-09-02 22:32:05	2026-09-02 22:32:45
129	App\\Models\\Client	2	campaign	Papiro	aaa — bbb	{"campaign_id":42,"campaign_type":"review","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 23:02:09	2026-09-02 23:02:09
130	App\\Models\\Client	1	campaign	Papiro	aaa — bbb	{"campaign_id":42,"campaign_type":"review","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-02 23:02:09	2026-09-02 23:02:09
131	App\\Models\\Client	4	campaign	Papiro	aaa — bbb	{"campaign_id":42,"campaign_type":"review","restaurant_name":"Papiro","card_id":"6"}	2026-09-02 23:02:33	2026-09-02 23:02:09	2026-09-02 23:02:33
132	App\\Models\\Client	2	campaign	Papiro	Récompense — aaa	{"campaign_id":43,"campaign_type":"reward","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 23:05:29	2026-09-02 23:05:29
133	App\\Models\\Client	1	campaign	Papiro	Récompense — aaa	{"campaign_id":43,"campaign_type":"reward","restaurant_name":"Papiro","card_id":"1","reward_id":"4"}	\N	2026-09-02 23:05:29	2026-09-02 23:05:29
135	App\\Models\\Client	2	campaign	Papiro	aaa	{"campaign_id":44,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 23:06:04	2026-09-02 23:06:04
136	App\\Models\\Client	1	campaign	Papiro	aaa	{"campaign_id":44,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-02 23:06:04	2026-09-02 23:06:04
138	App\\Models\\Client	2	campaign	Papiro	aaaa	{"campaign_id":45,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 23:07:34	2026-09-02 23:07:34
139	App\\Models\\Client	1	campaign	Papiro	aaaa	{"campaign_id":45,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-02 23:07:34	2026-09-02 23:07:34
141	App\\Models\\Client	2	campaign	Papiro	aaaa — bbb	{"campaign_id":46,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 23:07:56	2026-09-02 23:07:56
142	App\\Models\\Client	1	campaign	Papiro	aaaa — bbb	{"campaign_id":46,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-02 23:07:56	2026-09-02 23:07:56
144	App\\Models\\Client	2	campaign	Papiro	avis	{"campaign_id":47,"campaign_type":"review","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 23:18:16	2026-09-02 23:18:16
145	App\\Models\\Client	1	campaign	Papiro	avis	{"campaign_id":47,"campaign_type":"review","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-02 23:18:16	2026-09-02 23:18:16
147	App\\Models\\Client	2	campaign	Papiro	parrainage	{"campaign_id":48,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 23:20:43	2026-09-02 23:20:43
115	App\\Models\\Client	4	campaign	Papiro	aaaaa — vbbh	{"campaign_id":35,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/J9NQlADBqe07tLuPUAMxMm1HjI7IuPd4dNePSUuv.jpg","card_id":"6"}	2026-09-20 13:41:34	2026-09-02 21:52:59	2026-09-20 13:41:34
119	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-09-20 13:41:34	2026-09-02 22:21:29	2026-09-20 13:41:34
120	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-09-20 13:41:34	2026-09-02 22:26:44	2026-09-20 13:41:34
121	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-09-20 13:41:34	2026-09-02 22:27:00	2026-09-20 13:41:34
148	App\\Models\\Client	1	campaign	Papiro	parrainage	{"campaign_id":48,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-02 23:20:43	2026-09-02 23:20:43
461	App\\Models\\Restaurant	44	merchant_new_review	Nouvel avis ⭐	Bella vous a laissé un avis (5/5).	{"review_id":7,"rating":5}	\N	2026-11-26 16:30:32	2026-11-26 16:30:32
150	App\\Models\\Client	2	campaign	Papiro	récompense	{"campaign_id":49,"campaign_type":"reward","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-02 23:21:06	2026-09-02 23:21:06
151	App\\Models\\Client	1	campaign	Papiro	récompense	{"campaign_id":49,"campaign_type":"reward","restaurant_name":"Papiro","card_id":"1","reward_id":"4"}	\N	2026-09-02 23:21:06	2026-09-02 23:21:06
473	App\\Models\\Restaurant	29	merchant_new_client	Nouveau client 👋	Bella a rejoint votre programme de fidélité.	[]	\N	2026-11-26 19:51:55	2026-11-26 19:51:55
483	App\\Models\\Client	31	campaign	aaqqmmm	notif web 2 — web 2	{"campaign_id":124,"campaign_type":"promotion","restaurant_name":"aaqqmmm","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZweJU3zVdFJZ6xpgKYyJgB4UP4bzlbPy78sK1Sqp.jpg","card_id":"41"}	\N	2026-11-26 20:38:07	2026-11-26 20:38:07
484	App\\Models\\Client	18	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"23"}	\N	2026-11-26 20:43:11	2026-11-26 20:43:11
155	App\\Models\\Client	2	campaign	Papiro	avis	{"campaign_id":52,"campaign_type":"review","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 00:39:15	2026-09-03 00:39:15
156	App\\Models\\Client	1	campaign	Papiro	avis	{"campaign_id":52,"campaign_type":"review","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 00:39:15	2026-09-03 00:39:15
485	App\\Models\\Client	19	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"24"}	\N	2026-11-26 20:43:11	2026-11-26 20:43:11
158	App\\Models\\Client	2	campaign	Papiro	Campagne SMS — oooo	{"campaign_id":9,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 00:49:28	2026-09-03 00:49:28
159	App\\Models\\Client	1	campaign	Papiro	Campagne SMS — oooo	{"campaign_id":9,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 00:49:28	2026-09-03 00:49:28
160	App\\Models\\Client	2	campaign	Papiro	Campagne SMS — programmé	{"campaign_id":13,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 00:49:29	2026-09-03 00:49:29
161	App\\Models\\Client	1	campaign	Papiro	Campagne SMS — programmé	{"campaign_id":13,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 00:49:29	2026-09-03 00:49:29
162	App\\Models\\Client	2	campaign	Papiro	22h — bbb	{"campaign_id":37,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/UjmPXYaCPTQAZGj96jQh2WrRMhvjmbiOlKGH6nLI.jpg","card_id":"4"}	\N	2026-09-03 00:49:29	2026-09-03 00:49:29
163	App\\Models\\Client	1	campaign	Papiro	22h — bbb	{"campaign_id":37,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/UjmPXYaCPTQAZGj96jQh2WrRMhvjmbiOlKGH6nLI.jpg","card_id":"1"}	\N	2026-09-03 00:49:29	2026-09-03 00:49:29
486	App\\Models\\Client	20	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"25"}	\N	2026-11-26 20:43:11	2026-11-26 20:43:11
165	App\\Models\\Client	2	campaign	Papiro	tampon	{"campaign_id":53,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 00:49:40	2026-09-03 00:49:40
166	App\\Models\\Client	1	campaign	Papiro	tampon	{"campaign_id":53,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 00:49:40	2026-09-03 00:49:40
487	App\\Models\\Client	27	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"32"}	\N	2026-11-26 20:43:11	2026-11-26 20:43:11
168	App\\Models\\Client	2	campaign	Papiro	nnnn	{"campaign_id":55,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 01:04:09	2026-09-03 01:04:09
169	App\\Models\\Client	1	campaign	Papiro	nnnn	{"campaign_id":55,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 01:04:09	2026-09-03 01:04:09
488	App\\Models\\Client	21	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"26"}	\N	2026-11-26 20:43:11	2026-11-26 20:43:11
173	App\\Models\\Client	2	campaign	Papiro	ccc	{"campaign_id":56,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 01:21:19	2026-09-03 01:21:19
174	App\\Models\\Client	1	campaign	Papiro	ccc	{"campaign_id":56,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 01:21:19	2026-09-03 01:21:19
176	App\\Models\\Client	2	campaign	Papiro	aviii	{"campaign_id":57,"campaign_type":"review","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 01:30:02	2026-09-03 01:30:02
177	App\\Models\\Client	1	campaign	Papiro	aviii	{"campaign_id":57,"campaign_type":"review","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 01:30:02	2026-09-03 01:30:02
180	App\\Models\\Client	2	campaign	Papiro	Promo de weekend	{"campaign_id":65,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZV9xSIotKqu0BKltimNXJQ1EsxVVX9jXCPH7imKD.jpg","card_id":"4"}	\N	2026-09-03 10:13:03	2026-09-03 10:13:03
181	App\\Models\\Client	1	campaign	Papiro	Promo de weekend	{"campaign_id":65,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZV9xSIotKqu0BKltimNXJQ1EsxVVX9jXCPH7imKD.jpg","card_id":"1"}	\N	2026-09-03 10:13:03	2026-09-03 10:13:03
219	App\\Models\\Restaurant	17	merchant_referral_new	Nouveau parrainage 🤝	Dev a rejoint grâce au parrainage de Kokou Médard.	[]	\N	2026-09-03 16:13:27	2026-09-03 16:13:27
220	App\\Models\\Restaurant	17	merchant_new_client	Nouveau client 👋	Dev a rejoint votre programme de fidélité.	[]	\N	2026-09-03 16:13:27	2026-09-03 16:13:27
123	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-09-20 13:41:34	2026-09-02 22:27:45	2026-09-20 13:41:34
474	App\\Models\\Client	31	stamp_added	Tampon ajouté	+1 tampon chez aaqqmmm.	{"card_id":41,"value":1}	\N	2026-11-26 19:52:23	2026-11-26 19:52:23
562	App\\Models\\Restaurant	29	merchant_new_client	Nouveau client 👋	Matt a rejoint votre programme de fidélité.	[]	\N	2026-11-26 21:10:14	2026-11-26 21:10:14
184	App\\Models\\Client	2	campaign	Papiro	Plus qu'un tampon — aaaa	{"campaign_id":66,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 10:30:03	2026-09-03 10:30:03
185	App\\Models\\Client	1	campaign	Papiro	Plus qu'un tampon — aaaa	{"campaign_id":66,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 10:30:03	2026-09-03 10:30:03
188	App\\Models\\Client	7	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":14,"value":1}	\N	2026-09-03 10:41:24	2026-09-03 10:41:24
189	App\\Models\\Client	7	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":14,"value":1}	\N	2026-09-03 10:41:42	2026-09-03 10:41:42
190	App\\Models\\Client	7	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":14,"value":1}	\N	2026-09-03 10:41:53	2026-09-03 10:41:53
191	App\\Models\\Restaurant	1	fraud_alert	Action bloquée : Risque de fraude	Plus de 3 scans effectués au cours de la dernière heure pour la carte de ce client.	[]	2026-09-03 10:42:23	2026-09-03 10:42:04	2026-09-03 10:42:23
187	App\\Models\\Restaurant	1	merchant_new_client	Nouveau client 👋	Hélène a rejoint votre programme de fidélité.	[]	2026-09-03 10:42:44	2026-09-03 10:41:07	2026-09-03 10:42:44
183	App\\Models\\Restaurant	1	merchant_campaign_sent	Campagne envoyée 📨	Votre campagne « Plus qu'un tampon » a été publiée à 3 destinataire(s).	{"campaign_id":66}	2026-09-03 10:42:45	2026-09-03 10:30:00	2026-09-03 10:42:45
192	App\\Models\\Client	2	campaign	Papiro	avis	{"campaign_id":68,"campaign_type":"review","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 10:50:28	2026-09-03 10:50:28
193	App\\Models\\Client	1	campaign	Papiro	avis	{"campaign_id":68,"campaign_type":"review","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 10:50:28	2026-09-03 10:50:28
195	App\\Models\\Client	7	campaign	Papiro	avis	{"campaign_id":68,"campaign_type":"review","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-03 10:50:40	2026-09-03 10:50:40
199	App\\Models\\Client	7	campaign	Papiro	Promo — aaaa	{"campaign_id":67,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Bm4CirAHsNWRCsR5Vw2lR0r1VV17RpPN0LcpJptI.jpg","card_id":"14"}	\N	2026-09-03 10:51:12	2026-09-03 10:51:12
200	App\\Models\\Client	2	campaign	Papiro	aaaa	{"campaign_id":69,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 10:53:00	2026-09-03 10:53:00
201	App\\Models\\Client	1	campaign	Papiro	aaaa	{"campaign_id":69,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 10:53:00	2026-09-03 10:53:00
203	App\\Models\\Client	7	campaign	Papiro	aaaa	{"campaign_id":69,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-03 10:53:11	2026-09-03 10:53:11
204	App\\Models\\Restaurant	17	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	\N	2026-09-03 15:41:00	2026-09-03 15:41:00
206	App\\Models\\Restaurant	17	merchant_referral_new	Nouveau parrainage 🤝	Othnelio a rejoint grâce au parrainage de Kokou Médard.	[]	\N	2026-09-03 15:45:05	2026-09-03 15:45:05
207	App\\Models\\Restaurant	17	merchant_new_client	Nouveau client 👋	Othnelio a rejoint votre programme de fidélité.	[]	\N	2026-09-03 15:45:05	2026-09-03 15:45:05
208	App\\Models\\Restaurant	17	fraud_alert	Action bloquée : Risque de fraude	Le montant de l'achat (3 000 000 000 000 FCFA) dépasse la limite de sécurité (500 000 FCFA). (Client : Othnelio Raphaëlo Kengbo)	{"client_id":1}	\N	2026-09-03 15:47:02	2026-09-03 15:47:02
210	App\\Models\\Restaurant	17	merchant_referral_valid	Parrainage validé ✅	Othnelio a effectué sa première opération — parrainage confirmé.	[]	\N	2026-09-03 15:47:25	2026-09-03 15:47:25
211	App\\Models\\Client	1	cashback_received	Cashback reçu	900 FCFA de cashback crédités chez maelys.	{"card_id":16}	\N	2026-09-03 15:47:25	2026-09-03 15:47:25
213	App\\Models\\Restaurant	17	merchant_referral_new	Nouveau parrainage 🤝	DigitalVison a rejoint grâce au parrainage de Kokou Médard.	[]	\N	2026-09-03 16:04:55	2026-09-03 16:04:55
214	App\\Models\\Restaurant	17	merchant_new_client	Nouveau client 👋	DigitalVison a rejoint votre programme de fidélité.	[]	\N	2026-09-03 16:04:55	2026-09-03 16:04:55
216	App\\Models\\Restaurant	17	merchant_referral_new	Nouveau parrainage 🤝	Otiii a rejoint grâce au parrainage de Kokou Médard.	[]	\N	2026-09-03 16:07:27	2026-09-03 16:07:27
217	App\\Models\\Restaurant	17	merchant_new_client	Nouveau client 👋	Otiii a rejoint votre programme de fidélité.	[]	\N	2026-09-03 16:07:27	2026-09-03 16:07:27
212	App\\Models\\Client	4	referral_pending	Parrainage en cours 👀	DigitalVison a rejoint grâce à votre parrainage — votre récompense arrive dès sa première visite !	[]	2026-09-08 18:31:29	2026-09-03 16:04:49	2026-09-08 18:31:29
218	App\\Models\\Client	4	referral_pending	Parrainage en cours 👀	Dev a rejoint grâce à votre parrainage — votre récompense arrive dès sa première visite !	[]	2026-09-08 19:44:07	2026-09-03 16:13:21	2026-09-08 19:44:07
209	App\\Models\\Client	4	referral_validated	Parrainage validé 🎉	Othnelio a rejoint le programme grâce à vous — votre récompense est débloquée !	[]	2026-09-08 22:45:59	2026-09-03 15:47:25	2026-09-08 22:45:59
215	App\\Models\\Client	4	referral_pending	Parrainage en cours 👀	Otiii a rejoint grâce à votre parrainage — votre récompense arrive dès sa première visite !	[]	2026-09-09 19:00:36	2026-09-03 16:07:21	2026-09-09 19:00:36
194	App\\Models\\Client	4	campaign	Papiro	avis	{"campaign_id":68,"campaign_type":"review","restaurant_name":"Papiro","card_id":"6"}	2026-09-09 19:00:43	2026-09-03 10:50:28	2026-09-09 19:00:43
202	App\\Models\\Client	4	campaign	Papiro	aaaa	{"campaign_id":69,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"6"}	2026-09-09 19:01:46	2026-09-03 10:53:00	2026-09-09 19:01:46
198	App\\Models\\Client	4	campaign	Papiro	Promo — aaaa	{"campaign_id":67,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Bm4CirAHsNWRCsR5Vw2lR0r1VV17RpPN0LcpJptI.jpg","card_id":"6"}	2026-09-09 19:02:20	2026-09-03 10:51:01	2026-09-09 19:02:20
182	App\\Models\\Client	4	campaign	Papiro	Promo de weekend	{"campaign_id":65,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZV9xSIotKqu0BKltimNXJQ1EsxVVX9jXCPH7imKD.jpg","card_id":"6"}	2026-09-09 19:02:32	2026-09-03 10:13:03	2026-09-09 19:02:32
197	App\\Models\\Restaurant	1	merchant_campaign_sent	Campagne envoyée 📨	Votre campagne « Promo » a été publiée à 2 destinataire(s).	{"campaign_id":67}	2026-09-10 17:22:20	2026-09-03 10:51:01	2026-09-10 17:22:20
196	App\\Models\\Restaurant	1	merchant_new_review	Nouvel avis ⭐	Hélène vous a laissé un avis (1/5).	{"review_id":4,"rating":1}	2026-09-10 17:22:45	2026-09-03 10:50:56	2026-09-10 17:22:45
458	App\\Models\\Client	31	campaign	Afriklub	Offre spéciale — revenez	{"campaign_id":109,"campaign_type":"reminder","restaurant_name":"Afriklub","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/gnDT8SzuYO9FU3kYM696aWOfasUeWlMUKmpnRAm3.jpg","card_id":"37"}	2026-11-26 16:30:38	2026-11-26 16:26:58	2026-11-26 16:30:38
222	App\\Models\\Restaurant	17	merchant_referral_new	Nouveau parrainage 🤝	KlinHome a rejoint grâce au parrainage de Kokou Médard.	[]	\N	2026-09-03 16:15:14	2026-09-03 16:15:14
223	App\\Models\\Restaurant	17	merchant_new_client	Nouveau client 👋	KlinHome a rejoint votre programme de fidélité.	[]	\N	2026-09-03 16:15:14	2026-09-03 16:15:14
221	App\\Models\\Client	4	referral_pending	Parrainage en cours 👀	KlinHome a rejoint grâce à votre parrainage — votre récompense arrive dès sa première visite !	[]	2026-09-03 21:10:55	2026-09-03 16:15:08	2026-09-03 21:10:55
224	App\\Models\\Client	7	stamp_removed	Tampon retiré	Un tampon a été retiré chez Papiro.	{"card_id":14,"value":1}	\N	2026-09-03 22:13:20	2026-09-03 22:13:20
225	App\\Models\\Client	2	campaign	Papiro	aaaa — bbbbb	{"campaign_id":70,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7XZ8TGz8sz8zKQCFWX3mUa3qb7XjNJdgFfeoGwU6.jpg","card_id":"4"}	\N	2026-09-03 23:25:20	2026-09-03 23:25:20
226	App\\Models\\Client	1	campaign	Papiro	aaaa — bbbbb	{"campaign_id":70,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7XZ8TGz8sz8zKQCFWX3mUa3qb7XjNJdgFfeoGwU6.jpg","card_id":"1"}	\N	2026-09-03 23:25:20	2026-09-03 23:25:20
227	App\\Models\\Client	7	campaign	Papiro	aaaa — bbbbb	{"campaign_id":70,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7XZ8TGz8sz8zKQCFWX3mUa3qb7XjNJdgFfeoGwU6.jpg","card_id":"14"}	\N	2026-09-03 23:25:20	2026-09-03 23:25:20
475	App\\Models\\Client	31	stamp_added	Tampon ajouté	+1 tampon chez aaqqmmm.	{"card_id":41,"value":1}	\N	2026-11-26 19:52:28	2026-11-26 19:52:28
228	App\\Models\\Client	4	campaign	Papiro	aaaa — bbbbb	{"campaign_id":70,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7XZ8TGz8sz8zKQCFWX3mUa3qb7XjNJdgFfeoGwU6.jpg","card_id":"6"}	2026-09-03 23:26:22	2026-09-03 23:25:31	2026-09-03 23:26:22
229	App\\Models\\Client	2	campaign	Papiro	rappelle	{"campaign_id":71,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 23:28:55	2026-09-03 23:28:55
230	App\\Models\\Client	1	campaign	Papiro	rappelle	{"campaign_id":71,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 23:28:55	2026-09-03 23:28:55
489	App\\Models\\Client	22	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"27"}	\N	2026-11-26 20:43:11	2026-11-26 20:43:11
490	App\\Models\\Client	23	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"28"}	\N	2026-11-26 20:43:11	2026-11-26 20:43:11
233	App\\Models\\Client	2	campaign	Papiro	avis	{"campaign_id":72,"campaign_type":"review","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 23:29:07	2026-09-03 23:29:07
234	App\\Models\\Client	1	campaign	Papiro	avis	{"campaign_id":72,"campaign_type":"review","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 23:29:07	2026-09-03 23:29:07
235	App\\Models\\Client	7	campaign	Papiro	avis	{"campaign_id":72,"campaign_type":"review","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-03 23:29:07	2026-09-03 23:29:07
237	App\\Models\\Client	2	campaign	Papiro	aaa	{"campaign_id":73,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 23:29:45	2026-09-03 23:29:45
238	App\\Models\\Client	1	campaign	Papiro	aaa	{"campaign_id":73,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 23:29:45	2026-09-03 23:29:45
239	App\\Models\\Client	7	campaign	Papiro	aaa	{"campaign_id":73,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-03 23:29:45	2026-09-03 23:29:45
241	App\\Models\\Client	2	campaign	Papiro	Parrainage	{"campaign_id":74,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-03 23:30:00	2026-09-03 23:30:00
242	App\\Models\\Client	1	campaign	Papiro	Parrainage	{"campaign_id":74,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-03 23:30:00	2026-09-03 23:30:00
243	App\\Models\\Client	7	campaign	Papiro	Parrainage	{"campaign_id":74,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-03 23:30:00	2026-09-03 23:30:00
232	App\\Models\\Client	4	campaign	Papiro	rappelle	{"campaign_id":71,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"6"}	2026-09-03 23:30:27	2026-09-03 23:29:01	2026-09-03 23:30:27
236	App\\Models\\Client	4	campaign	Papiro	avis	{"campaign_id":72,"campaign_type":"review","restaurant_name":"Papiro","card_id":"6"}	2026-09-03 23:30:38	2026-09-03 23:29:12	2026-09-03 23:30:38
240	App\\Models\\Client	4	campaign	Papiro	aaa	{"campaign_id":73,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"6"}	2026-09-03 23:30:50	2026-09-03 23:29:45	2026-09-03 23:30:50
244	App\\Models\\Client	4	campaign	Papiro	Parrainage	{"campaign_id":74,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"6"}	2026-09-03 23:31:10	2026-09-03 23:30:05	2026-09-03 23:31:10
246	App\\Models\\Client	2	campaign	Papiro	1aqq	{"campaign_id":75,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/LwTFMeCN2RcpgvFT20xukWctlAUP8AdfyQfygnJr.png","card_id":"4"}	\N	2026-09-04 00:19:16	2026-09-04 00:19:16
247	App\\Models\\Client	1	campaign	Papiro	1aqq	{"campaign_id":75,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/LwTFMeCN2RcpgvFT20xukWctlAUP8AdfyQfygnJr.png","card_id":"1"}	\N	2026-09-04 00:19:16	2026-09-04 00:19:16
248	App\\Models\\Client	7	campaign	Papiro	1aqq	{"campaign_id":75,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/LwTFMeCN2RcpgvFT20xukWctlAUP8AdfyQfygnJr.png","card_id":"14"}	\N	2026-09-04 00:19:16	2026-09-04 00:19:16
245	App\\Models\\Restaurant	1	merchant_new_review	Nouvel avis ⭐	Kokou Médard vous a laissé un avis (4/5).	{"review_id":5,"rating":4}	2026-09-12 01:30:40	2026-09-03 23:30:45	2026-09-12 01:30:40
231	App\\Models\\Client	7	campaign	Papiro	rappelle	{"campaign_id":71,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"14"}	2026-11-13 09:15:26	2026-09-03 23:28:55	2026-11-13 09:15:26
462	App\\Models\\Client	31	campaign	Afriklub	kkkkkk — kkkkkk	{"campaign_id":112,"campaign_type":"review","restaurant_name":"Afriklub","card_id":"37"}	\N	2026-11-26 16:43:15	2026-11-26 16:43:15
250	App\\Models\\Client	2	campaign	Papiro	aaaa	{"campaign_id":76,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/RliotDuJ0WWTXg8RgJY0GuWR5dyr3Iw7XH2Nrsg1.jpg","card_id":"4"}	\N	2026-09-04 00:25:27	2026-09-04 00:25:27
251	App\\Models\\Client	1	campaign	Papiro	aaaa	{"campaign_id":76,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/RliotDuJ0WWTXg8RgJY0GuWR5dyr3Iw7XH2Nrsg1.jpg","card_id":"1"}	\N	2026-09-04 00:25:27	2026-09-04 00:25:27
252	App\\Models\\Client	7	campaign	Papiro	aaaa	{"campaign_id":76,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/RliotDuJ0WWTXg8RgJY0GuWR5dyr3Iw7XH2Nrsg1.jpg","card_id":"14"}	\N	2026-09-04 00:25:27	2026-09-04 00:25:27
463	App\\Models\\Client	31	campaign	Afriklub	iiiii — iiiiii	{"campaign_id":113,"campaign_type":"review","restaurant_name":"Afriklub","card_id":"37"}	\N	2026-11-26 16:43:35	2026-11-26 16:43:35
254	App\\Models\\Client	2	campaign	Papiro	aaa	{"campaign_id":77,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/vKM3Qq52mJI5YG52H2z4YFsRrL5OLjo2wJDrpzFW.jpg","card_id":"4"}	\N	2026-09-04 00:27:06	2026-09-04 00:27:06
255	App\\Models\\Client	1	campaign	Papiro	aaa	{"campaign_id":77,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/vKM3Qq52mJI5YG52H2z4YFsRrL5OLjo2wJDrpzFW.jpg","card_id":"1"}	\N	2026-09-04 00:27:06	2026-09-04 00:27:06
256	App\\Models\\Client	7	campaign	Papiro	aaa	{"campaign_id":77,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/vKM3Qq52mJI5YG52H2z4YFsRrL5OLjo2wJDrpzFW.jpg","card_id":"14"}	\N	2026-09-04 00:27:06	2026-09-04 00:27:06
258	App\\Models\\Client	2	campaign	Papiro	aaa	{"campaign_id":78,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/DdXtE1f9LZVG2MAvYGUzYxxJfraMpAYjUqRSLaqx.jpg","card_id":"4"}	\N	2026-09-04 00:28:09	2026-09-04 00:28:09
259	App\\Models\\Client	1	campaign	Papiro	aaa	{"campaign_id":78,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/DdXtE1f9LZVG2MAvYGUzYxxJfraMpAYjUqRSLaqx.jpg","card_id":"1"}	\N	2026-09-04 00:28:09	2026-09-04 00:28:09
260	App\\Models\\Client	7	campaign	Papiro	aaa	{"campaign_id":78,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/DdXtE1f9LZVG2MAvYGUzYxxJfraMpAYjUqRSLaqx.jpg","card_id":"14"}	\N	2026-09-04 00:28:09	2026-09-04 00:28:09
262	App\\Models\\Client	2	campaign	Papiro	0000	{"campaign_id":79,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IgfKNLu16wA6RIZEoFzd8yfq3COm249M9KSdw3Kp.jpg","card_id":"4"}	\N	2026-09-08 11:27:17	2026-09-08 11:27:17
263	App\\Models\\Client	1	campaign	Papiro	0000	{"campaign_id":79,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IgfKNLu16wA6RIZEoFzd8yfq3COm249M9KSdw3Kp.jpg","card_id":"1"}	\N	2026-09-08 11:27:17	2026-09-08 11:27:17
264	App\\Models\\Client	7	campaign	Papiro	0000	{"campaign_id":79,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IgfKNLu16wA6RIZEoFzd8yfq3COm249M9KSdw3Kp.jpg","card_id":"14"}	\N	2026-09-08 11:27:17	2026-09-08 11:27:17
265	App\\Models\\Client	4	campaign	Papiro	0000	{"campaign_id":79,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IgfKNLu16wA6RIZEoFzd8yfq3COm249M9KSdw3Kp.jpg","card_id":"6"}	2026-09-08 16:21:15	2026-09-08 11:27:29	2026-09-08 16:21:15
257	App\\Models\\Client	4	campaign	Papiro	aaa	{"campaign_id":77,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/vKM3Qq52mJI5YG52H2z4YFsRrL5OLjo2wJDrpzFW.jpg","card_id":"6"}	2026-09-08 16:21:26	2026-09-04 00:27:12	2026-09-08 16:21:26
249	App\\Models\\Client	4	campaign	Papiro	1aqq	{"campaign_id":75,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/LwTFMeCN2RcpgvFT20xukWctlAUP8AdfyQfygnJr.png","card_id":"6"}	2026-09-08 16:21:31	2026-09-04 00:19:17	2026-09-08 16:21:31
205	App\\Models\\Client	4	referral_pending	Parrainage en cours 👀	Othnelio a rejoint grâce à votre parrainage — votre récompense arrive dès sa première visite !	[]	2026-09-08 16:28:18	2026-09-03 15:44:54	2026-09-08 16:28:18
261	App\\Models\\Client	4	campaign	Papiro	aaa	{"campaign_id":78,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/DdXtE1f9LZVG2MAvYGUzYxxJfraMpAYjUqRSLaqx.jpg","card_id":"6"}	2026-09-08 17:58:53	2026-09-04 00:28:14	2026-09-08 17:58:53
253	App\\Models\\Client	4	campaign	Papiro	aaaa	{"campaign_id":76,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/RliotDuJ0WWTXg8RgJY0GuWR5dyr3Iw7XH2Nrsg1.jpg","card_id":"6"}	2026-09-08 17:59:20	2026-09-04 00:25:39	2026-09-08 17:59:20
266	App\\Models\\Client	2	campaign	Papiro	promoo — Découvrir notre promotion de l'année avec le numéro du directeur d'étude	{"campaign_id":80,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7CsXR6qjkMK7y4Q944o9h2BvrnMcQNwMyJOphjiw.jpg","card_id":"4"}	\N	2026-09-09 23:21:27	2026-09-09 23:21:27
267	App\\Models\\Client	1	campaign	Papiro	promoo — Découvrir notre promotion de l'année avec le numéro du directeur d'étude	{"campaign_id":80,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7CsXR6qjkMK7y4Q944o9h2BvrnMcQNwMyJOphjiw.jpg","card_id":"1"}	\N	2026-09-09 23:21:27	2026-09-09 23:21:27
268	App\\Models\\Client	7	campaign	Papiro	promoo — Découvrir notre promotion de l'année avec le numéro du directeur d'étude	{"campaign_id":80,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7CsXR6qjkMK7y4Q944o9h2BvrnMcQNwMyJOphjiw.jpg","card_id":"14"}	\N	2026-09-09 23:21:27	2026-09-09 23:21:27
270	App\\Models\\Client	2	campaign	Papiro	votre avis compte — comment vous allez aujourd'hui ?	{"campaign_id":81,"campaign_type":"review","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-09 23:22:16	2026-09-09 23:22:16
122	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-09-20 13:41:34	2026-09-02 22:27:24	2026-09-20 13:41:34
271	App\\Models\\Client	1	campaign	Papiro	votre avis compte — comment vous allez aujourd'hui ?	{"campaign_id":81,"campaign_type":"review","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-09 23:22:17	2026-09-09 23:22:17
272	App\\Models\\Client	7	campaign	Papiro	votre avis compte — comment vous allez aujourd'hui ?	{"campaign_id":81,"campaign_type":"review","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-09 23:22:17	2026-09-09 23:22:17
464	App\\Models\\Client	31	campaign	Afriklub	qqqq — qqqq	{"campaign_id":114,"campaign_type":"promotion","restaurant_name":"Afriklub","card_id":"37"}	\N	2026-11-26 16:44:05	2026-11-26 16:44:05
274	App\\Models\\Client	2	campaign	Papiro	parrainez vos amis	{"campaign_id":82,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-09 23:22:57	2026-09-09 23:22:57
275	App\\Models\\Client	1	campaign	Papiro	parrainez vos amis	{"campaign_id":82,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-09 23:22:57	2026-09-09 23:22:57
276	App\\Models\\Client	7	campaign	Papiro	parrainez vos amis	{"campaign_id":82,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-09 23:22:57	2026-09-09 23:22:57
476	App\\Models\\Client	31	stamp_added	Tampon ajouté	+1 tampon chez aaqqmmm.	{"card_id":41,"value":1}	\N	2026-11-26 19:52:34	2026-11-26 19:52:34
278	App\\Models\\Client	2	campaign	Papiro	vous nous manquez	{"campaign_id":83,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-09 23:23:19	2026-09-09 23:23:19
279	App\\Models\\Client	1	campaign	Papiro	vous nous manquez	{"campaign_id":83,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-09 23:23:19	2026-09-09 23:23:19
280	App\\Models\\Client	7	campaign	Papiro	vous nous manquez	{"campaign_id":83,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-09 23:23:19	2026-09-09 23:23:19
491	App\\Models\\Client	24	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"29"}	\N	2026-11-26 20:43:12	2026-11-26 20:43:12
283	App\\Models\\Client	2	campaign	Papiro	-30% cette semaine	{"campaign_id":84,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ondaFloFXo6tVqw3rRopis6dy4bU8Fitcwi2Kpww.jpg","card_id":"4"}	\N	2026-09-09 23:23:56	2026-09-09 23:23:56
284	App\\Models\\Client	1	campaign	Papiro	-30% cette semaine	{"campaign_id":84,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ondaFloFXo6tVqw3rRopis6dy4bU8Fitcwi2Kpww.jpg","card_id":"1"}	\N	2026-09-09 23:23:56	2026-09-09 23:23:56
285	App\\Models\\Client	7	campaign	Papiro	-30% cette semaine	{"campaign_id":84,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ondaFloFXo6tVqw3rRopis6dy4bU8Fitcwi2Kpww.jpg","card_id":"14"}	\N	2026-09-09 23:23:56	2026-09-09 23:23:56
288	App\\Models\\Client	2	campaign	Papiro	Promotion chez DigitalVision !!!	{"campaign_id":85,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/8M0JjkY4k7Z6Fd9OYKSLl2ohPFKMngv7Y7ojLWlg.jpg","card_id":"4"}	\N	2026-09-09 23:30:02	2026-09-09 23:30:02
289	App\\Models\\Client	1	campaign	Papiro	Promotion chez DigitalVision !!!	{"campaign_id":85,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/8M0JjkY4k7Z6Fd9OYKSLl2ohPFKMngv7Y7ojLWlg.jpg","card_id":"1"}	\N	2026-09-09 23:30:02	2026-09-09 23:30:02
290	App\\Models\\Client	7	campaign	Papiro	Promotion chez DigitalVision !!!	{"campaign_id":85,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/8M0JjkY4k7Z6Fd9OYKSLl2ohPFKMngv7Y7ojLWlg.jpg","card_id":"14"}	\N	2026-09-09 23:30:02	2026-09-09 23:30:02
292	App\\Models\\Client	7	stamp_removed	Tampon retiré	Un tampon a été retiré chez Papiro.	{"card_id":14,"value":1}	\N	2026-09-10 17:13:50	2026-09-10 17:13:50
294	App\\Models\\Client	2	campaign	Papiro	frs — Venez oooh	{"campaign_id":86,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"4"}	\N	2026-09-10 17:21:32	2026-09-10 17:21:32
295	App\\Models\\Client	1	campaign	Papiro	frs — Venez oooh	{"campaign_id":86,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"1"}	\N	2026-09-10 17:21:32	2026-09-10 17:21:32
296	App\\Models\\Client	7	campaign	Papiro	frs — Venez oooh	{"campaign_id":86,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"14"}	\N	2026-09-10 17:21:32	2026-09-10 17:21:32
297	App\\Models\\Client	4	campaign	Papiro	frs — Venez oooh	{"campaign_id":86,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"6"}	2026-09-10 20:30:37	2026-09-10 17:21:38	2026-09-10 20:30:37
179	App\\Models\\Restaurant	1	merchant_campaign_sent	Campagne envoyée 📨	Votre campagne « Promo de weekend » a été publiée à 3 destinataire(s).	{"campaign_id":65}	2026-09-11 23:09:05	2026-09-03 10:13:00	2026-09-11 23:09:05
282	App\\Models\\Restaurant	1	merchant_sms_low	Crédit faible 📉	Il ne vous reste que 8 crédit(s) de notification. Pensez à recharger.	[]	2026-09-12 01:30:40	2026-09-09 23:23:56	2026-09-12 01:30:40
287	App\\Models\\Restaurant	1	merchant_campaign_sent	Campagne envoyée 📨	Votre campagne « Promotion chez DigitalVision !!! » a été publiée à 4 destinataire(s).	{"campaign_id":85}	2026-09-12 01:30:40	2026-09-09 23:30:00	2026-09-12 01:30:40
293	App\\Models\\Restaurant	1	merchant_sms_depleted	Crédit épuisé ⚠️	Votre crédit de notifications est épuisé. Rechargez pour continuer à envoyer des campagnes.	[]	2026-09-12 01:30:40	2026-09-10 17:21:29	2026-09-12 01:30:40
291	App\\Models\\Client	4	campaign	Papiro	Promotion chez DigitalVision !!!	{"campaign_id":85,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/8M0JjkY4k7Z6Fd9OYKSLl2ohPFKMngv7Y7ojLWlg.jpg","card_id":"6"}	2026-09-20 13:41:10	2026-09-09 23:30:07	2026-09-20 13:41:10
281	App\\Models\\Client	4	campaign	Papiro	vous nous manquez	{"campaign_id":83,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:19	2026-09-09 23:23:25	2026-09-20 13:41:19
269	App\\Models\\Client	4	campaign	Papiro	promoo — Découvrir notre promotion de l'année avec le numéro du directeur d'étude	{"campaign_id":80,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7CsXR6qjkMK7y4Q944o9h2BvrnMcQNwMyJOphjiw.jpg","card_id":"6"}	2026-09-20 13:41:22	2026-09-09 23:21:39	2026-09-20 13:41:22
273	App\\Models\\Client	4	campaign	Papiro	votre avis compte — comment vous allez aujourd'hui ?	{"campaign_id":81,"campaign_type":"review","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:34	2026-09-09 23:22:22	2026-09-20 13:41:34
124	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-09-20 13:41:34	2026-09-02 22:27:56	2026-09-20 13:41:34
125	App\\Models\\Client	4	reward_unlocked	Récompense débloquée 🎁	Récompense débloquée : 1 café offert	{"reward_id":11}	2026-09-20 13:41:34	2026-09-02 22:28:07	2026-09-20 13:41:34
137	App\\Models\\Client	4	campaign	Papiro	aaa	{"campaign_id":44,"campaign_type":"reminder","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:34	2026-09-02 23:06:04	2026-09-20 13:41:34
152	App\\Models\\Client	4	campaign	Papiro	récompense	{"campaign_id":49,"campaign_type":"reward","restaurant_name":"Papiro","card_id":"6","reward_id":"11"}	2026-09-20 13:41:34	2026-09-02 23:21:06	2026-09-20 13:41:34
153	App\\Models\\Client	4	campaign	Papiro	récompense	{"campaign_id":50,"campaign_type":"reward","restaurant_name":"Papiro","card_id":"6","reward_id":"11"}	2026-09-20 13:41:34	2026-09-02 23:32:58	2026-09-20 13:41:34
154	App\\Models\\Client	4	campaign	LPV	aaaa	{"campaign_id":51,"campaign_type":"promotion","restaurant_name":"LPV","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/GdIT0bPqelEhT8RQr6Bq8vqdtRFixxFdP8Q2hapI.jpg","card_id":"11"}	2026-09-20 13:41:34	2026-09-03 00:32:39	2026-09-20 13:41:34
157	App\\Models\\Client	4	campaign	Papiro	avis	{"campaign_id":52,"campaign_type":"review","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:34	2026-09-03 00:39:16	2026-09-20 13:41:34
164	App\\Models\\Client	4	campaign	Papiro	22h — bbb	{"campaign_id":37,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/UjmPXYaCPTQAZGj96jQh2WrRMhvjmbiOlKGH6nLI.jpg","card_id":"6"}	2026-09-20 13:41:34	2026-09-03 00:49:29	2026-09-20 13:41:34
167	App\\Models\\Client	4	campaign	Papiro	tampon	{"campaign_id":53,"campaign_type":"progress","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:34	2026-09-03 00:49:40	2026-09-20 13:41:34
170	App\\Models\\Client	4	campaign	Papiro	nnnn	{"campaign_id":55,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:34	2026-09-03 01:04:09	2026-09-20 13:41:34
171	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-09-20 13:41:34	2026-09-03 01:09:02	2026-09-20 13:41:34
172	App\\Models\\Client	4	campaign	Papiro	aaa	{"campaign_id":54,"campaign_type":"reward","restaurant_name":"Papiro","card_id":"6","reward_id":"11"}	2026-09-20 13:41:34	2026-09-03 01:21:07	2026-09-20 13:41:34
175	App\\Models\\Client	4	campaign	Papiro	ccc	{"campaign_id":56,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:34	2026-09-03 01:21:19	2026-09-20 13:41:34
178	App\\Models\\Client	4	campaign	Papiro	aviii	{"campaign_id":57,"campaign_type":"review","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:34	2026-09-03 01:30:02	2026-09-20 13:41:34
277	App\\Models\\Client	4	campaign	Papiro	parrainez vos amis	{"campaign_id":82,"campaign_type":"referral","restaurant_name":"Papiro","card_id":"6"}	2026-09-20 13:41:34	2026-09-09 23:23:03	2026-09-20 13:41:34
286	App\\Models\\Client	4	campaign	Papiro	-30% cette semaine	{"campaign_id":84,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ondaFloFXo6tVqw3rRopis6dy4bU8Fitcwi2Kpww.jpg","card_id":"6"}	2026-09-20 13:41:34	2026-09-09 23:24:02	2026-09-20 13:41:34
298	App\\Models\\Client	2	campaign	Papiro	Offre spéciale — C'est week-end rejoignez nous sur le Rooftop de notre établissement pour célébrer nos 10 ans d'ouverture au togo avec nos celebre ambassadeurs.	{"campaign_id":88,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/TzqrdRC5djXA9JUHSJZBGtuvJ8o35dd72Fscare1.jpg","card_id":"4"}	\N	2026-09-21 11:36:14	2026-09-21 11:36:14
299	App\\Models\\Client	1	campaign	Papiro	Offre spéciale — C'est week-end rejoignez nous sur le Rooftop de notre établissement pour célébrer nos 10 ans d'ouverture au togo avec nos celebre ambassadeurs.	{"campaign_id":88,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/TzqrdRC5djXA9JUHSJZBGtuvJ8o35dd72Fscare1.jpg","card_id":"1"}	\N	2026-09-21 11:36:14	2026-09-21 11:36:14
300	App\\Models\\Client	7	campaign	Papiro	Offre spéciale — C'est week-end rejoignez nous sur le Rooftop de notre établissement pour célébrer nos 10 ans d'ouverture au togo avec nos celebre ambassadeurs.	{"campaign_id":88,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/TzqrdRC5djXA9JUHSJZBGtuvJ8o35dd72Fscare1.jpg","card_id":"14"}	\N	2026-09-21 11:36:14	2026-09-21 11:36:14
301	App\\Models\\Client	4	campaign	Papiro	Offre spéciale — C'est week-end rejoignez nous sur le Rooftop de notre établissement pour célébrer nos 10 ans d'ouverture au togo avec nos celebre ambassadeurs.	{"campaign_id":88,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/TzqrdRC5djXA9JUHSJZBGtuvJ8o35dd72Fscare1.jpg","card_id":"6"}	2026-09-21 11:37:24	2026-09-21 11:36:26	2026-09-21 11:37:24
466	App\\Models\\Client	31	campaign	Bamboo	iiii — hhhhh	{"campaign_id":116,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"38"}	\N	2026-11-26 17:20:24	2026-11-26 17:20:24
302	App\\Models\\Client	4	proximity_alert	C'est l'heure de votre pause ! ☕	Faites une halte chez nous et débloquez votre prochaine récompense.	{"type":"proximity_alert","restaurant_id":"1","restaurant_name":"Papiro","card_id":"6","distance_m":3}	2026-09-21 23:12:42	2026-09-21 23:07:31	2026-09-21 23:12:42
465	App\\Models\\Client	31	campaign	Bamboo	ssssq — sssss	{"campaign_id":115,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"38"}	2026-11-26 17:20:51	2026-11-26 17:19:18	2026-11-26 17:20:51
470	App\\Models\\Client	33	campaign	Hélène tresse	aaaa — aaaa	{"campaign_id":117,"campaign_type":"review","restaurant_name":"H\\u00e9l\\u00e8ne tresse","card_id":"40"}	\N	2026-11-26 18:47:28	2026-11-26 18:47:28
305	App\\Models\\Client	4	campaign	Bamboo	Offre spéciale — Profitez de nos offres	{"campaign_id":90,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/99N1OLDIcMtc2pzwhPCFzzoVM6JmaoVPNxfSdbqn.jpg","card_id":"21"}	2026-09-24 21:40:49	2026-09-24 21:36:04	2026-09-24 21:40:49
306	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Bamboo.	{"card_id":21,"value":1}	2026-09-24 21:44:45	2026-09-24 21:42:54	2026-09-24 21:44:45
303	App\\Models\\Restaurant	28	merchant_new_client	Nouveau client 👋	Kokou Médard a rejoint votre programme de fidélité.	[]	2026-09-24 21:47:58	2026-09-23 22:33:28	2026-09-24 21:47:58
304	App\\Models\\Restaurant	28	merchant_campaign_sent	Campagne envoyée 📨	Votre campagne « Offre spéciale » a été publiée à 1 destinataire(s).	{"campaign_id":90}	2026-09-24 21:48:01	2026-09-24 21:36:03	2026-09-24 21:48:01
307	App\\Models\\Client	4	stamp_removed	Tampon retiré	Un tampon a été retiré chez Bamboo.	{"card_id":21,"value":1}	2026-09-24 22:00:24	2026-09-24 21:44:33	2026-09-24 22:00:24
308	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Bamboo.	{"card_id":21,"value":1}	2026-09-24 22:00:24	2026-09-24 21:45:33	2026-09-24 22:00:24
310	App\\Models\\Client	4	proximity_alert	Vous êtes tout près de nous !	Passez nous voir et profitez de vos avantages fidélité.	{"type":"proximity_alert","restaurant_id":"28","restaurant_name":"Bamboo","card_id":"21","distance_m":1}	2026-09-24 21:47:46	2026-09-24 21:47:29	2026-09-24 21:47:46
309	App\\Models\\Client	4	campaign	Bamboo	aaa — aaa	{"campaign_id":92,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/zujqDR67cIlSzMDHtU07Ga6WJkWZ16rH0IioUgbb.jpg","card_id":"21"}	2026-09-24 22:00:24	2026-09-24 21:47:21	2026-09-24 22:00:24
311	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-09-28 14:25:50	2026-09-27 23:42:38	2026-09-28 14:25:50
312	App\\Models\\Client	4	campaign	Bamboo	aaaa — bbbbb	{"campaign_id":94,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/0KFnj4KI18Z0elrftbjzLVoTVEweQrJH4ZWSk8y5.jpg","card_id":"21"}	2026-09-30 01:36:08	2026-09-29 22:58:52	2026-09-30 01:36:08
316	App\\Models\\Restaurant	28	merchant_campaign_sent	Campagne envoyée 📨	Votre campagne « fcm test 🫨 » a été publiée à 1 destinataire(s).	{"campaign_id":95}	\N	2026-09-30 02:04:01	2026-09-30 02:04:01
317	App\\Models\\Client	4	campaign	Bamboo	fcm test 🫨 — aaa	{"campaign_id":95,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/JW7NgCQPy62fYfyEJg04ObuouAwCsHb6KEhtpYnM.jpg","card_id":"21"}	2026-09-30 19:35:29	2026-09-30 02:04:02	2026-09-30 19:35:29
314	App\\Models\\Client	4	campaign	Bamboo	Offre spéciale🤪 — aaaa	{"campaign_id":97,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/v9FWFbdJ98o8EbetH2kgitQb7SPQkoqTciQT9K4v.jpg","card_id":"21"}	2026-09-30 19:35:48	2026-09-30 01:59:05	2026-09-30 19:35:48
315	App\\Models\\Client	4	campaign	Bamboo	aaa — aaa	{"campaign_id":98,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/sOLrv1SNtJtQi54XCB7NBzdCalWX6HKD3eAkCYPE.jpg","card_id":"21"}	2026-09-30 19:35:56	2026-09-30 02:00:47	2026-09-30 19:35:56
313	App\\Models\\Client	4	campaign	Bamboo	fcm test 🫨 — aaaa	{"campaign_id":96,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/xbKERXUDCuiSNEw0Pw2qc75plIfwGJnQatA6HGey.jpg","card_id":"21"}	2026-09-30 19:36:17	2026-09-30 01:56:33	2026-09-30 19:36:17
319	App\\Models\\Client	4	proximity_alert	C'est l'heure de votre pause ! ☕	Faites une halte chez nous et débloquez votre prochaine récompense.	{"type":"proximity_alert","restaurant_id":"1","restaurant_name":"Papiro","card_id":"6","distance_m":146}	2026-09-30 20:32:56	2026-09-30 20:26:35	2026-09-30 20:32:56
318	App\\Models\\Client	4	proximity_alert	Vous êtes tout près de nous !	Passez nous voir et profitez de vos avantages fidélité.	{"type":"proximity_alert","restaurant_id":"28","restaurant_name":"Bamboo","card_id":"21","distance_m":144}	2026-09-30 20:33:03	2026-09-30 20:26:35	2026-09-30 20:33:03
321	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	\N	2026-10-01 15:34:13	2026-10-01 15:34:13
322	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	\N	2026-10-01 15:34:17	2026-10-01 15:34:17
324	App\\Models\\Restaurant	1	fraud_alert	Action bloquée : Risque de fraude	Plus de 3 scans effectués au cours de la dernière heure pour la carte de ce client. (Client : Kokou Médard)	{"client_id":4}	\N	2026-10-01 15:34:26	2026-10-01 15:34:26
326	App\\Models\\Client	4	campaign	Bamboo	aaa — aaa	{"campaign_id":98,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/sOLrv1SNtJtQi54XCB7NBzdCalWX6HKD3eAkCYPE.jpg","card_id":"21"}	\N	2026-10-01 15:50:57	2026-10-01 15:50:57
327	App\\Models\\Restaurant	38	merchant_new_client	Nouveau client 👋	Kokou a rejoint votre programme de fidélité.	[]	\N	2026-10-01 17:43:15	2026-10-01 17:43:15
329	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Bamboo.	{"card_id":21,"value":1}	\N	2026-10-01 17:51:18	2026-10-01 17:51:18
330	App\\Models\\Client	4	campaign	aaaağ	aaaaa — aaaaa	{"campaign_id":101,"campaign_type":"promotion","restaurant_name":"aaaa\\u011f","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/JBDMrdFBITMc1hK1f3KHjSLFfwyODmLLIER0QRYW.jpg","card_id":"22"}	\N	2026-10-01 18:06:46	2026-10-01 18:06:46
331	App\\Models\\Client	4	campaign	aaaağ	avis — avis	{"campaign_id":102,"campaign_type":"review","restaurant_name":"aaaa\\u011f","card_id":"22"}	2026-10-06 15:52:04	2026-10-01 18:07:36	2026-10-06 15:52:04
332	App\\Models\\Restaurant	38	merchant_new_review	Nouvel avis ⭐	Kokou vous a laissé un avis (5/5).	{"review_id":6,"rating":5}	\N	2026-10-06 15:52:15	2026-10-06 15:52:15
328	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez aaaağ.	{"card_id":22,"value":1}	2026-10-08 16:40:54	2026-10-01 17:44:27	2026-10-08 16:40:54
320	App\\Models\\Client	4	campaign	Bamboo	Offre spéciale — aaaa	{"campaign_id":99,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/YjbTg91Up8sQIYnLlwQgcYd51i2dH1c0ygBvYJIo.jpg","card_id":"21"}	2026-10-08 16:40:58	2026-10-01 14:54:15	2026-10-08 16:40:58
323	App\\Models\\Client	4	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":6,"value":1}	2026-10-08 23:52:00	2026-10-01 15:34:21	2026-10-08 23:52:00
333	App\\Models\\Client	4	campaign	Bamboo	offre spéciale — aaa	{"campaign_id":103,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/6tqFM5pDqxPXEUqH0RN4BkDuxjAiiheB6SBj0j3F.jpg","card_id":"21"}	\N	2026-10-08 23:53:14	2026-10-08 23:53:14
334	App\\Models\\Client	4	campaign	Bamboo	offre spéciale — aaa	{"campaign_id":103,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/6tqFM5pDqxPXEUqH0RN4BkDuxjAiiheB6SBj0j3F.jpg","card_id":"21"}	\N	2026-10-09 00:13:35	2026-10-09 00:13:35
335	App\\Models\\Client	4	proximity_alert	C'est l'heure de votre pause ! ☕	Faites une halte chez nous et débloquez votre prochaine récompense.	{"type":"proximity_alert","restaurant_id":"1","restaurant_name":"Papiro","card_id":"6","distance_m":3}	\N	2026-10-23 06:53:51	2026-10-23 06:53:51
336	App\\Models\\Client	4	proximity_alert	Vous êtes tout près de nous !	Passez nous voir et profitez de vos avantages fidélité.	{"type":"proximity_alert","restaurant_id":"28","restaurant_name":"Bamboo","card_id":"21","distance_m":3}	\N	2026-10-23 06:53:51	2026-10-23 06:53:51
337	App\\Models\\Client	4	campaign	Bamboo	Offre spéciale🤪 — aaaa	{"campaign_id":97,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/v9FWFbdJ98o8EbetH2kgitQb7SPQkoqTciQT9K4v.jpg","card_id":"21"}	\N	2026-10-23 07:27:54	2026-10-23 07:27:54
338	App\\Models\\Client	4	campaign	Bamboo	offre spéciale — aaa	{"campaign_id":103,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/6tqFM5pDqxPXEUqH0RN4BkDuxjAiiheB6SBj0j3F.jpg","card_id":"21"}	2026-11-13 12:14:54	2026-10-24 10:30:04	2026-11-13 12:14:54
339	App\\Models\\Client	1	proximity_alert	C'est l'heure de votre pause ! ☕	Faites une halte chez nous et débloquez votre prochaine récompense.	{"type":"proximity_alert","restaurant_id":"1","restaurant_name":"Papiro","card_id":"1","distance_m":1}	\N	2026-11-15 22:56:50	2026-11-15 22:56:50
340	App\\Models\\Client	4	proximity_alert	C'est l'heure de votre pause ! ☕	Faites une halte chez nous et débloquez votre prochaine récompense.	{"type":"proximity_alert","restaurant_id":"1","restaurant_name":"Papiro","card_id":"6","distance_m":4}	\N	2026-11-15 22:59:21	2026-11-15 22:59:21
341	App\\Models\\Client	4	proximity_alert	Vous êtes tout près de nous !	Passez nous voir et profitez de vos avantages fidélité.	{"type":"proximity_alert","restaurant_id":"28","restaurant_name":"Bamboo","card_id":"21","distance_m":1}	\N	2026-11-15 22:59:21	2026-11-15 22:59:21
342	App\\Models\\Client	4	campaign	Bamboo	offre spéciale — aaa	{"campaign_id":103,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/6tqFM5pDqxPXEUqH0RN4BkDuxjAiiheB6SBj0j3F.jpg","card_id":"21"}	\N	2026-11-25 23:42:06	2026-11-25 23:42:06
343	App\\Models\\Client	4	campaign	Bamboo	Offre spéciale🤪 — aaaa	{"campaign_id":97,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/v9FWFbdJ98o8EbetH2kgitQb7SPQkoqTciQT9K4v.jpg","card_id":"21"}	\N	2026-11-25 23:43:35	2026-11-25 23:43:35
344	App\\Models\\Restaurant	1	merchant_new_client	Nouveau client 👋	Eli'psy a rejoint votre programme de fidélité.	[]	\N	2026-11-26 11:12:07	2026-11-26 11:12:07
345	App\\Models\\Restaurant	28	merchant_new_client	Nouveau client 👋	Eli'psy a rejoint votre programme de fidélité.	[]	\N	2026-11-26 11:18:42	2026-11-26 11:18:42
346	App\\Models\\Client	30	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":35,"value":1}	\N	2026-11-26 11:32:14	2026-11-26 11:32:14
347	App\\Models\\Client	30	stamp_added	Tampon ajouté	+1 tampon chez Papiro.	{"card_id":35,"value":1}	\N	2026-11-26 11:32:32	2026-11-26 11:32:32
348	App\\Models\\Client	2	campaign	Papiro	Offre spéciale — C'est week-end rejoignez nous sur le Rooftop de notre établissement pour célébrer nos 10 ans d'ouverture au togo avec nos celebre ambassadeurs.	{"campaign_id":88,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/TzqrdRC5djXA9JUHSJZBGtuvJ8o35dd72Fscare1.jpg","card_id":"4"}	\N	2026-11-26 11:33:11	2026-11-26 11:33:11
349	App\\Models\\Client	1	campaign	Papiro	Offre spéciale — C'est week-end rejoignez nous sur le Rooftop de notre établissement pour célébrer nos 10 ans d'ouverture au togo avec nos celebre ambassadeurs.	{"campaign_id":88,"campaign_type":"promotion","restaurant_name":"Papiro","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/TzqrdRC5djXA9JUHSJZBGtuvJ8o35dd72Fscare1.jpg","card_id":"1"}	\N	2026-11-26 11:33:11	2026-11-26 11:33:11
350	App\\Models\\Client	2	campaign	Papiro	promooo — aaaaa	{"campaign_id":104,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"4"}	\N	2026-11-26 11:33:50	2026-11-26 11:33:50
351	App\\Models\\Client	1	campaign	Papiro	promooo — aaaaa	{"campaign_id":104,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"1"}	\N	2026-11-26 11:33:50	2026-11-26 11:33:50
352	App\\Models\\Client	7	campaign	Papiro	promooo — aaaaa	{"campaign_id":104,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"14"}	\N	2026-11-26 11:33:50	2026-11-26 11:33:50
353	App\\Models\\Client	4	campaign	Papiro	promooo — aaaaa	{"campaign_id":104,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"6"}	\N	2026-11-26 11:34:01	2026-11-26 11:34:01
354	App\\Models\\Client	30	campaign	Papiro	promooo — aaaaa	{"campaign_id":104,"campaign_type":"promotion","restaurant_name":"Papiro","card_id":"35"}	\N	2026-11-26 11:34:12	2026-11-26 11:34:12
355	App\\Models\\Restaurant	44	merchant_new_client	Nouveau client 👋	Bella a rejoint votre programme de fidélité.	[]	\N	2026-11-26 12:46:54	2026-11-26 12:46:54
356	App\\Models\\Client	31	stamp_added	Tampon ajouté	+1 tampon chez Afriklub.	{"card_id":37,"value":1}	\N	2026-11-26 12:53:55	2026-11-26 12:53:55
357	App\\Models\\Client	31	stamp_added	Tampon ajouté	+1 tampon chez Afriklub.	{"card_id":37,"value":1}	\N	2026-11-26 12:54:01	2026-11-26 12:54:01
358	App\\Models\\Client	31	stamp_added	Tampon ajouté	+1 tampon chez Afriklub.	{"card_id":37,"value":1}	\N	2026-11-26 12:54:15	2026-11-26 12:54:15
359	App\\Models\\Client	31	campaign	Afriklub	promo — aaaa	{"campaign_id":105,"campaign_type":"promotion","restaurant_name":"Afriklub","card_id":"37"}	\N	2026-11-26 12:55:19	2026-11-26 12:55:19
360	App\\Models\\Client	31	campaign	Afriklub	promo — aaaa	{"campaign_id":105,"campaign_type":"promotion","restaurant_name":"Afriklub","card_id":"37"}	\N	2026-11-26 12:55:55	2026-11-26 12:55:55
361	App\\Models\\Client	31	campaign	Afriklub	promo — aaaa	{"campaign_id":105,"campaign_type":"promotion","restaurant_name":"Afriklub","card_id":"37"}	2026-11-26 13:01:27	2026-11-26 12:56:07	2026-11-26 13:01:27
362	App\\Models\\Restaurant	28	merchant_new_client	Nouveau client 👋	Bella a rejoint votre programme de fidélité.	[]	\N	2026-11-26 13:15:38	2026-11-26 13:15:38
363	App\\Models\\Client	31	stamp_added	Tampon ajouté	+1 tampon chez Bamboo.	{"card_id":38,"value":1}	\N	2026-11-26 13:16:28	2026-11-26 13:16:28
364	App\\Models\\Client	31	stamp_added	Tampon ajouté	+1 tampon chez Bamboo.	{"card_id":38,"value":1}	\N	2026-11-26 13:16:32	2026-11-26 13:16:32
365	App\\Models\\Client	4	campaign	Bamboo	offre spéciale — aaa	{"campaign_id":103,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/6tqFM5pDqxPXEUqH0RN4BkDuxjAiiheB6SBj0j3F.jpg","card_id":"21"}	\N	2026-11-26 13:17:18	2026-11-26 13:17:18
366	App\\Models\\Client	4	campaign	Bamboo	Offre spéciale🤪 — aaaa	{"campaign_id":97,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/v9FWFbdJ98o8EbetH2kgitQb7SPQkoqTciQT9K4v.jpg","card_id":"21"}	\N	2026-11-26 13:17:35	2026-11-26 13:17:35
367	App\\Models\\Client	18	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"23"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
368	App\\Models\\Client	19	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"24"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
369	App\\Models\\Client	20	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"25"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
370	App\\Models\\Client	27	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"32"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
371	App\\Models\\Client	21	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"26"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
372	App\\Models\\Client	22	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"27"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
373	App\\Models\\Client	23	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"28"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
374	App\\Models\\Client	24	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"29"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
375	App\\Models\\Client	25	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"30"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
376	App\\Models\\Client	4	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"21"}	\N	2026-11-26 13:19:35	2026-11-26 13:19:35
377	App\\Models\\Client	26	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"31"}	\N	2026-11-26 13:19:47	2026-11-26 13:19:47
378	App\\Models\\Client	28	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"33"}	\N	2026-11-26 13:19:47	2026-11-26 13:19:47
379	App\\Models\\Client	29	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"34"}	\N	2026-11-26 13:19:47	2026-11-26 13:19:47
380	App\\Models\\Client	30	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"36"}	\N	2026-11-26 13:19:47	2026-11-26 13:19:47
467	App\\Models\\Restaurant	28	merchant_new_review	Nouvel avis ⭐	Bella vous a laissé un avis (5/5).	{"review_id":8,"rating":5}	\N	2026-11-26 17:20:53	2026-11-26 17:20:53
381	App\\Models\\Client	31	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"38"}	2026-11-26 13:20:27	2026-11-26 13:19:47	2026-11-26 13:20:27
382	App\\Models\\Client	21	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"26"}	\N	2026-11-26 14:18:00	2026-11-26 14:18:00
383	App\\Models\\Client	22	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"27"}	\N	2026-11-26 14:18:00	2026-11-26 14:18:00
384	App\\Models\\Client	23	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"28"}	\N	2026-11-26 14:18:00	2026-11-26 14:18:00
385	App\\Models\\Client	24	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"29"}	\N	2026-11-26 14:18:01	2026-11-26 14:18:01
386	App\\Models\\Client	25	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"30"}	\N	2026-11-26 14:18:01	2026-11-26 14:18:01
387	App\\Models\\Client	4	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"21"}	\N	2026-11-26 14:18:01	2026-11-26 14:18:01
388	App\\Models\\Client	26	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"31"}	\N	2026-11-26 14:18:18	2026-11-26 14:18:18
389	App\\Models\\Client	28	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"33"}	\N	2026-11-26 14:18:18	2026-11-26 14:18:18
390	App\\Models\\Client	29	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"34"}	\N	2026-11-26 14:18:18	2026-11-26 14:18:18
391	App\\Models\\Client	30	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"36"}	\N	2026-11-26 14:18:18	2026-11-26 14:18:18
392	App\\Models\\Client	31	campaign	Bamboo	Notez nous !!! — recommandez nous.	{"campaign_id":106,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"38"}	\N	2026-11-26 14:18:18	2026-11-26 14:18:18
393	App\\Models\\Restaurant	28	merchant_new_client	Nouveau client 👋	Matt a rejoint votre programme de fidélité.	[]	\N	2026-11-26 15:47:42	2026-11-26 15:47:42
394	App\\Models\\Client	18	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"23"}	\N	2026-11-26 16:02:07	2026-11-26 16:02:07
395	App\\Models\\Client	19	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"24"}	\N	2026-11-26 16:02:07	2026-11-26 16:02:07
396	App\\Models\\Client	20	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"25"}	\N	2026-11-26 16:02:07	2026-11-26 16:02:07
397	App\\Models\\Client	27	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"32"}	\N	2026-11-26 16:02:08	2026-11-26 16:02:08
398	App\\Models\\Client	21	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"26"}	\N	2026-11-26 16:02:08	2026-11-26 16:02:08
399	App\\Models\\Client	22	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"27"}	\N	2026-11-26 16:02:08	2026-11-26 16:02:08
477	App\\Models\\Client	31	campaign	aaqqmmm	aaaaa — oooo	{"campaign_id":120,"campaign_type":"reminder","restaurant_name":"aaqqmmm","card_id":"41"}	\N	2026-11-26 19:54:09	2026-11-26 19:54:09
400	App\\Models\\Client	23	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"28"}	\N	2026-11-26 16:02:08	2026-11-26 16:02:08
401	App\\Models\\Client	24	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"29"}	\N	2026-11-26 16:02:08	2026-11-26 16:02:08
402	App\\Models\\Client	25	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"30"}	\N	2026-11-26 16:02:08	2026-11-26 16:02:08
403	App\\Models\\Client	4	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"21"}	\N	2026-11-26 16:02:08	2026-11-26 16:02:08
404	App\\Models\\Client	26	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"31"}	\N	2026-11-26 16:02:25	2026-11-26 16:02:25
405	App\\Models\\Client	28	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"33"}	\N	2026-11-26 16:02:25	2026-11-26 16:02:25
406	App\\Models\\Client	29	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"34"}	\N	2026-11-26 16:02:25	2026-11-26 16:02:25
407	App\\Models\\Client	30	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"36"}	\N	2026-11-26 16:02:25	2026-11-26 16:02:25
408	App\\Models\\Client	31	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"38"}	\N	2026-11-26 16:02:25	2026-11-26 16:02:25
409	App\\Models\\Client	32	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"39"}	\N	2026-11-26 16:02:25	2026-11-26 16:02:25
410	App\\Models\\Client	18	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"23"}	\N	2026-11-26 16:08:02	2026-11-26 16:08:02
411	App\\Models\\Client	19	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"24"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
412	App\\Models\\Client	20	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"25"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
413	App\\Models\\Client	27	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"32"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
414	App\\Models\\Client	21	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"26"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
415	App\\Models\\Client	22	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"27"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
416	App\\Models\\Client	23	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"28"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
417	App\\Models\\Client	24	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"29"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
418	App\\Models\\Client	25	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"30"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
419	App\\Models\\Client	4	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"21"}	\N	2026-11-26 16:08:03	2026-11-26 16:08:03
420	App\\Models\\Client	26	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"31"}	\N	2026-11-26 16:08:14	2026-11-26 16:08:14
421	App\\Models\\Client	28	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"33"}	\N	2026-11-26 16:08:14	2026-11-26 16:08:14
422	App\\Models\\Client	29	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"34"}	\N	2026-11-26 16:08:14	2026-11-26 16:08:14
423	App\\Models\\Client	30	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"36"}	\N	2026-11-26 16:08:14	2026-11-26 16:08:14
424	App\\Models\\Client	31	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"38"}	\N	2026-11-26 16:08:14	2026-11-26 16:08:14
425	App\\Models\\Client	32	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"39"}	\N	2026-11-26 16:08:14	2026-11-26 16:08:14
426	App\\Models\\Client	18	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"23"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
427	App\\Models\\Client	19	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"24"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
428	App\\Models\\Client	20	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"25"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
429	App\\Models\\Client	27	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"32"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
430	App\\Models\\Client	21	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"26"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
431	App\\Models\\Client	22	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"27"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
432	App\\Models\\Client	23	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"28"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
433	App\\Models\\Client	24	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"29"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
434	App\\Models\\Client	25	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"30"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
435	App\\Models\\Client	26	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"31"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
436	App\\Models\\Client	28	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"33"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
437	App\\Models\\Client	29	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"34"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
438	App\\Models\\Client	30	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"36"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
439	App\\Models\\Client	31	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"38"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
440	App\\Models\\Client	32	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"39"}	\N	2026-11-26 16:10:00	2026-11-26 16:10:00
441	App\\Models\\Restaurant	28	merchant_sms_low	Crédit faible 📉	Il ne vous reste que 5 crédit(s) de notification. Pensez à recharger.	[]	\N	2026-11-26 16:10:22	2026-11-26 16:10:22
442	App\\Models\\Client	18	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"23"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
443	App\\Models\\Client	19	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"24"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
444	App\\Models\\Client	20	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"25"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
445	App\\Models\\Client	27	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"32"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
468	App\\Models\\Restaurant	45	merchant_new_client	Nouveau client 👋	Akouété a rejoint votre programme de fidélité.	[]	\N	2026-11-26 18:44:35	2026-11-26 18:44:35
446	App\\Models\\Client	21	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"26"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
447	App\\Models\\Client	22	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"27"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
448	App\\Models\\Client	23	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"28"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
449	App\\Models\\Client	24	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"29"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
450	App\\Models\\Client	25	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"30"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
451	App\\Models\\Client	4	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"21"}	\N	2026-11-26 16:10:24	2026-11-26 16:10:24
452	App\\Models\\Client	26	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"31"}	\N	2026-11-26 16:10:36	2026-11-26 16:10:36
453	App\\Models\\Client	28	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"33"}	\N	2026-11-26 16:10:36	2026-11-26 16:10:36
454	App\\Models\\Client	29	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"34"}	\N	2026-11-26 16:10:36	2026-11-26 16:10:36
455	App\\Models\\Client	30	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"36"}	\N	2026-11-26 16:10:36	2026-11-26 16:10:36
456	App\\Models\\Client	31	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"38"}	\N	2026-11-26 16:10:36	2026-11-26 16:10:36
457	App\\Models\\Client	32	campaign	Bamboo	pop promo — aaa	{"campaign_id":108,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aEsq2wcCndaBkwcCIc8s9ua4sHlOn91rYCY497Ws.jpg","card_id":"39"}	\N	2026-11-26 16:10:36	2026-11-26 16:10:36
469	App\\Models\\Client	33	stamp_added	Tampon ajouté	+1 tampon chez Hélène tresse.	{"card_id":40,"value":1}	\N	2026-11-26 18:46:13	2026-11-26 18:46:13
478	App\\Models\\Client	31	campaign	aaqqmmm	promooo — oooo	{"campaign_id":121,"campaign_type":"promotion","restaurant_name":"aaqqmmm","card_id":"41"}	\N	2026-11-26 19:54:15	2026-11-26 19:54:15
479	App\\Models\\Client	31	campaign	aaqqmmm	Notif program — oooo	{"campaign_id":122,"campaign_type":"promotion","restaurant_name":"aaqqmmm","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aH2ImMQN9eggjUOhGaZ69GZsMCzS6lT8mgHW3AkJ.jpg","card_id":"41"}	\N	2026-11-26 19:54:29	2026-11-26 19:54:29
492	App\\Models\\Client	25	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"30"}	\N	2026-11-26 20:43:12	2026-11-26 20:43:12
493	App\\Models\\Client	4	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"21"}	\N	2026-11-26 20:43:12	2026-11-26 20:43:12
494	App\\Models\\Client	26	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"31"}	\N	2026-11-26 20:43:24	2026-11-26 20:43:24
495	App\\Models\\Client	28	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"33"}	\N	2026-11-26 20:43:24	2026-11-26 20:43:24
496	App\\Models\\Client	29	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"34"}	\N	2026-11-26 20:43:24	2026-11-26 20:43:24
497	App\\Models\\Client	30	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"36"}	\N	2026-11-26 20:43:24	2026-11-26 20:43:24
498	App\\Models\\Client	31	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"38"}	\N	2026-11-26 20:43:24	2026-11-26 20:43:24
499	App\\Models\\Client	32	campaign	Bamboo	promo web — web	{"campaign_id":125,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/aPBVmjzz1gupSpcp1ToLJDDMDxF13YTqh1Zjjv2W.jpg","card_id":"39"}	\N	2026-11-26 20:43:36	2026-11-26 20:43:36
545	App\\Models\\Client	31	campaign	Bamboo	ssssq — sssss	{"campaign_id":115,"campaign_type":"review","restaurant_name":"Bamboo","card_id":"38"}	\N	2026-11-26 20:57:42	2026-11-26 20:57:42
500	App\\Models\\Client	18	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"23"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
501	App\\Models\\Client	19	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"24"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
502	App\\Models\\Client	20	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"25"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
503	App\\Models\\Client	27	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"32"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
504	App\\Models\\Client	21	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"26"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
505	App\\Models\\Client	22	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"27"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
506	App\\Models\\Client	23	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"28"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
507	App\\Models\\Client	24	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"29"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
508	App\\Models\\Client	25	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"30"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
509	App\\Models\\Client	4	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"21"}	\N	2026-11-26 20:45:58	2026-11-26 20:45:58
510	App\\Models\\Client	26	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"31"}	\N	2026-11-26 20:46:10	2026-11-26 20:46:10
511	App\\Models\\Client	28	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"33"}	\N	2026-11-26 20:46:10	2026-11-26 20:46:10
512	App\\Models\\Client	29	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"34"}	\N	2026-11-26 20:46:10	2026-11-26 20:46:10
513	App\\Models\\Client	30	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"36"}	\N	2026-11-26 20:46:10	2026-11-26 20:46:10
514	App\\Models\\Client	31	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"38"}	\N	2026-11-26 20:46:10	2026-11-26 20:46:10
515	App\\Models\\Client	32	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"39"}	\N	2026-11-26 20:46:16	2026-11-26 20:46:16
516	App\\Models\\Client	18	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"23"}	\N	2026-11-26 20:51:50	2026-11-26 20:51:50
517	App\\Models\\Client	19	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"24"}	\N	2026-11-26 20:51:50	2026-11-26 20:51:50
518	App\\Models\\Client	20	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"25"}	\N	2026-11-26 20:51:50	2026-11-26 20:51:50
519	App\\Models\\Client	27	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"32"}	\N	2026-11-26 20:51:50	2026-11-26 20:51:50
520	App\\Models\\Client	21	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"26"}	\N	2026-11-26 20:51:50	2026-11-26 20:51:50
521	App\\Models\\Client	22	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"27"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
522	App\\Models\\Client	23	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"28"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
523	App\\Models\\Client	24	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"29"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
524	App\\Models\\Client	25	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"30"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
525	App\\Models\\Client	26	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"31"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
526	App\\Models\\Client	28	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"33"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
527	App\\Models\\Client	29	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"34"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
528	App\\Models\\Client	30	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"36"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
529	App\\Models\\Client	32	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"39"}	\N	2026-11-26 20:51:51	2026-11-26 20:51:51
530	App\\Models\\Client	18	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"23"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
531	App\\Models\\Client	19	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"24"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
532	App\\Models\\Client	20	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"25"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
533	App\\Models\\Client	27	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"32"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
534	App\\Models\\Client	21	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"26"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
535	App\\Models\\Client	22	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"27"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
536	App\\Models\\Client	23	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"28"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
537	App\\Models\\Client	24	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"29"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
538	App\\Models\\Client	25	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"30"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
539	App\\Models\\Client	26	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"31"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
540	App\\Models\\Client	28	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"33"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
541	App\\Models\\Client	29	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"34"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
542	App\\Models\\Client	30	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"36"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
543	App\\Models\\Client	32	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"39"}	\N	2026-11-26 20:52:03	2026-11-26 20:52:03
546	App\\Models\\Client	18	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"23"}	\N	2026-11-26 20:58:00	2026-11-26 20:58:00
547	App\\Models\\Client	19	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"24"}	\N	2026-11-26 20:58:00	2026-11-26 20:58:00
548	App\\Models\\Client	20	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"25"}	\N	2026-11-26 20:58:00	2026-11-26 20:58:00
549	App\\Models\\Client	27	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"32"}	\N	2026-11-26 20:58:00	2026-11-26 20:58:00
550	App\\Models\\Client	21	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"26"}	\N	2026-11-26 20:58:00	2026-11-26 20:58:00
551	App\\Models\\Client	22	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"27"}	\N	2026-11-26 20:58:00	2026-11-26 20:58:00
552	App\\Models\\Client	23	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"28"}	\N	2026-11-26 20:58:00	2026-11-26 20:58:00
553	App\\Models\\Client	24	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"29"}	\N	2026-11-26 20:58:01	2026-11-26 20:58:01
554	App\\Models\\Client	25	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"30"}	\N	2026-11-26 20:58:01	2026-11-26 20:58:01
555	App\\Models\\Client	4	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"21"}	\N	2026-11-26 20:58:01	2026-11-26 20:58:01
556	App\\Models\\Client	26	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"31"}	\N	2026-11-26 20:58:12	2026-11-26 20:58:12
557	App\\Models\\Client	28	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"33"}	\N	2026-11-26 20:58:12	2026-11-26 20:58:12
558	App\\Models\\Client	29	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"34"}	\N	2026-11-26 20:58:12	2026-11-26 20:58:12
559	App\\Models\\Client	30	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"36"}	\N	2026-11-26 20:58:12	2026-11-26 20:58:12
560	App\\Models\\Client	31	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"38"}	\N	2026-11-26 20:58:12	2026-11-26 20:58:12
561	App\\Models\\Client	32	campaign	Bamboo	promo — aaa	{"campaign_id":107,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/FOYXCwcpC2fnz6gUpqY8FYZDmXA2bEPEZtI865Fx.jpg","card_id":"39"}	\N	2026-11-26 20:58:18	2026-11-26 20:58:18
563	App\\Models\\Client	31	campaign	aaqqmmm	aaaaa — oooo	{"campaign_id":120,"campaign_type":"reminder","restaurant_name":"aaqqmmm","card_id":"41"}	\N	2026-11-26 21:10:40	2026-11-26 21:10:40
564	App\\Models\\Client	31	campaign	aaqqmmm	aoooo — oooo	{"campaign_id":127,"campaign_type":"promotion","restaurant_name":"aaqqmmm","card_id":"41"}	\N	2026-11-26 21:11:16	2026-11-26 21:11:16
565	App\\Models\\Client	32	campaign	aaqqmmm	aoooo — oooo	{"campaign_id":127,"campaign_type":"promotion","restaurant_name":"aaqqmmm","card_id":"42"}	\N	2026-11-26 21:11:16	2026-11-26 21:11:16
566	App\\Models\\Client	18	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"23"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
567	App\\Models\\Client	19	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"24"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
568	App\\Models\\Client	20	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"25"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
569	App\\Models\\Client	27	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"32"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
570	App\\Models\\Client	21	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"26"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
571	App\\Models\\Client	22	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"27"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
572	App\\Models\\Client	23	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"28"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
573	App\\Models\\Client	24	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"29"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
574	App\\Models\\Client	25	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"30"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
575	App\\Models\\Client	4	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"21"}	\N	2026-11-26 21:17:15	2026-11-26 21:17:15
576	App\\Models\\Client	26	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"31"}	\N	2026-11-26 21:17:26	2026-11-26 21:17:26
577	App\\Models\\Client	28	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"33"}	\N	2026-11-26 21:17:26	2026-11-26 21:17:26
578	App\\Models\\Client	29	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"34"}	\N	2026-11-26 21:17:26	2026-11-26 21:17:26
579	App\\Models\\Client	30	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"36"}	\N	2026-11-26 21:17:26	2026-11-26 21:17:26
580	App\\Models\\Client	31	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"38"}	\N	2026-11-26 21:17:26	2026-11-26 21:17:26
581	App\\Models\\Client	32	campaign	Bamboo	Offre week-end — abonnez vous	{"campaign_id":126,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/yZOwBdyF6mmNZdSiaVSfGxfbwxqeQhaMZ8TIIrFs.jpg","card_id":"39"}	\N	2026-11-26 21:17:27	2026-11-26 21:17:27
582	App\\Models\\Client	31	campaign	aaqqmmm	aoooo — oooo	{"campaign_id":127,"campaign_type":"promotion","restaurant_name":"aaqqmmm","card_id":"41"}	\N	2026-11-26 21:22:06	2026-11-26 21:22:06
583	App\\Models\\Client	32	campaign	aaqqmmm	aoooo — oooo	{"campaign_id":127,"campaign_type":"promotion","restaurant_name":"aaqqmmm","card_id":"42"}	\N	2026-11-26 21:22:06	2026-11-26 21:22:06
584	App\\Models\\Client	31	campaign	aaqqmmm	notif web 2 — web 2	{"campaign_id":124,"campaign_type":"promotion","restaurant_name":"aaqqmmm","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZweJU3zVdFJZ6xpgKYyJgB4UP4bzlbPy78sK1Sqp.jpg","card_id":"41"}	\N	2026-11-26 21:22:24	2026-11-26 21:22:24
585	App\\Models\\Client	31	campaign	aaqqmmm	ooooo — opoo	{"campaign_id":128,"campaign_type":"promotion","restaurant_name":"aaqqmmm","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/KdkoEUX8LYC03vJKvHOPZBXxBIcma3EGnFEuVPQQ.jpg","card_id":"41"}	\N	2026-11-26 21:23:33	2026-11-26 21:23:33
586	App\\Models\\Client	32	campaign	aaqqmmm	ooooo — opoo	{"campaign_id":128,"campaign_type":"promotion","restaurant_name":"aaqqmmm","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/KdkoEUX8LYC03vJKvHOPZBXxBIcma3EGnFEuVPQQ.jpg","card_id":"42"}	\N	2026-11-26 21:23:33	2026-11-26 21:23:33
587	App\\Models\\Client	31	campaign	Bamboo	oooo — oooo	{"campaign_id":129,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/40qh6IFZobZekUgopDydN4tBu6OUIXlPT5snsvOg.jpg","card_id":"38"}	\N	2026-11-26 21:32:08	2026-11-26 21:32:08
588	App\\Models\\Client	32	campaign	Bamboo	oooo — oooo	{"campaign_id":129,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/40qh6IFZobZekUgopDydN4tBu6OUIXlPT5snsvOg.jpg","card_id":"39"}	\N	2026-11-26 21:32:08	2026-11-26 21:32:08
589	App\\Models\\Client	18	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"23"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
590	App\\Models\\Client	19	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"24"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
591	App\\Models\\Client	20	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"25"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
592	App\\Models\\Client	27	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"32"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
593	App\\Models\\Client	21	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"26"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
594	App\\Models\\Client	22	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"27"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
595	App\\Models\\Client	23	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"28"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
596	App\\Models\\Client	24	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"29"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
597	App\\Models\\Client	25	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"30"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
598	App\\Models\\Client	4	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"21"}	\N	2026-11-26 21:32:44	2026-11-26 21:32:44
599	App\\Models\\Client	26	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"31"}	\N	2026-11-26 21:32:55	2026-11-26 21:32:55
600	App\\Models\\Client	28	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"33"}	\N	2026-11-26 21:32:55	2026-11-26 21:32:55
601	App\\Models\\Client	29	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"34"}	\N	2026-11-26 21:32:55	2026-11-26 21:32:55
602	App\\Models\\Client	30	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"36"}	\N	2026-11-26 21:32:56	2026-11-26 21:32:56
603	App\\Models\\Client	31	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"38"}	\N	2026-11-26 21:32:56	2026-11-26 21:32:56
604	App\\Models\\Client	32	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"39"}	\N	2026-11-26 21:32:56	2026-11-26 21:32:56
605	App\\Models\\Client	31	campaign	Bamboo	fffff — jjjjjj	{"campaign_id":131,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7glYzHvJeiS8r4vW4nPYGkBRvycMT77wRfApKgVN.jpg","card_id":"38"}	\N	2026-11-26 21:34:23	2026-11-26 21:34:23
606	App\\Models\\Client	32	campaign	Bamboo	fffff — jjjjjj	{"campaign_id":131,"campaign_type":"promotion","restaurant_name":"Bamboo","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7glYzHvJeiS8r4vW4nPYGkBRvycMT77wRfApKgVN.jpg","card_id":"39"}	\N	2026-11-26 21:34:23	2026-11-26 21:34:23
607	App\\Models\\Client	31	campaign	aaqqmmm	ooooo — jjjjj	{"campaign_id":132,"campaign_type":"review","restaurant_name":"aaqqmmm","card_id":"41"}	\N	2026-11-26 21:47:14	2026-11-26 21:47:14
608	App\\Models\\Client	32	campaign	aaqqmmm	ooooo — jjjjj	{"campaign_id":132,"campaign_type":"review","restaurant_name":"aaqqmmm","card_id":"42"}	\N	2026-11-26 21:47:20	2026-11-26 21:47:20
609	App\\Models\\Client	31	campaign	aaqqmmm	vvvvv — vvvvvvv	{"campaign_id":133,"campaign_type":"review","restaurant_name":"aaqqmmm","card_id":"41"}	\N	2026-11-26 21:51:23	2026-11-26 21:51:23
610	App\\Models\\Client	32	campaign	aaqqmmm	vvvvv — vvvvvvv	{"campaign_id":133,"campaign_type":"review","restaurant_name":"aaqqmmm","card_id":"42"}	\N	2026-11-26 21:51:41	2026-11-26 21:51:41
611	App\\Models\\Client	31	campaign	aaqqmmm	vvvvv — vvvvvvv	{"campaign_id":133,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-26 22:40:22	2026-11-26 22:40:22
612	App\\Models\\Client	32	campaign	aaqqmmm	vvvvv — vvvvvvv	{"campaign_id":133,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-26 22:40:33	2026-11-26 22:40:33
613	App\\Models\\Client	31	campaign	aaqqmmm	ooooo — jjjjj	{"campaign_id":132,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-26 22:40:45	2026-11-26 22:40:45
614	App\\Models\\Client	32	campaign	aaqqmmm	ooooo — jjjjj	{"campaign_id":132,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-26 22:40:51	2026-11-26 22:40:51
615	App\\Models\\Client	31	campaign	aaqqmmm	ooooo — opoo	{"campaign_id":128,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/KdkoEUX8LYC03vJKvHOPZBXxBIcma3EGnFEuVPQQ.jpg","card_id":"41"}	\N	2026-11-26 22:41:41	2026-11-26 22:41:41
616	App\\Models\\Client	32	campaign	aaqqmmm	ooooo — opoo	{"campaign_id":128,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/KdkoEUX8LYC03vJKvHOPZBXxBIcma3EGnFEuVPQQ.jpg","card_id":"42"}	\N	2026-11-26 22:41:47	2026-11-26 22:41:47
617	App\\Models\\Client	31	campaign	aaqqmmm	offre — offre	{"campaign_id":134,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-26 22:45:08	2026-11-26 22:45:08
618	App\\Models\\Client	32	campaign	aaqqmmm	offre — offre	{"campaign_id":134,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-26 22:45:19	2026-11-26 22:45:19
619	App\\Models\\Client	31	campaign	aaqqmmm	ooooo — opoo	{"campaign_id":128,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/KdkoEUX8LYC03vJKvHOPZBXxBIcma3EGnFEuVPQQ.jpg","card_id":"41"}	\N	2026-11-26 22:48:41	2026-11-26 22:48:41
620	App\\Models\\Client	32	campaign	aaqqmmm	ooooo — opoo	{"campaign_id":128,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/KdkoEUX8LYC03vJKvHOPZBXxBIcma3EGnFEuVPQQ.jpg","card_id":"42"}	\N	2026-11-26 22:48:47	2026-11-26 22:48:47
621	App\\Models\\Client	31	campaign	aaqqmmm	ooooo — jjjjj	{"campaign_id":132,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-26 22:49:58	2026-11-26 22:49:58
622	App\\Models\\Client	32	campaign	aaqqmmm	ooooo — jjjjj	{"campaign_id":132,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-26 22:50:10	2026-11-26 22:50:10
625	App\\Models\\Client	32	campaign	MedRest	El papiro — pour tous	{"campaign_id":135,"campaign_type":"promotion","restaurant_id":"46","restaurant_name":"MedRest","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ySp2OiPpqerDUcr5qGmByh2LIo6R983wFATiQTLc.jpg","card_id":"43"}	2026-11-26 23:01:16	2026-11-26 23:01:01	2026-11-26 23:01:16
626	App\\Models\\Client	31	campaign	aaqqmmm	offre — offre	{"campaign_id":134,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-26 23:28:12	2026-11-26 23:28:12
627	App\\Models\\Client	32	campaign	aaqqmmm	offre — offre	{"campaign_id":134,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-26 23:28:23	2026-11-26 23:28:23
623	App\\Models\\Restaurant	46	merchant_new_client	Nouveau client 👋	Matt a rejoint votre programme de fidélité.	{"restaurant_id":"46","restaurant_name":"MedRest"}	\N	2026-11-26 22:57:07	2026-11-26 22:57:07
624	App\\Models\\Client	32	stamp_added	MedRest • Tampon ajouté	+1 tampon ajouté sur votre carte.	{"card_id":43,"value":1,"restaurant_id":"46","restaurant_name":"MedRest"}	\N	2026-11-26 22:57:53	2026-11-26 22:57:53
628	App\\Models\\Client	31	campaign	aaqqmmm	offre — offre	{"campaign_id":134,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-27 07:52:25	2026-11-27 07:52:25
629	App\\Models\\Client	32	campaign	aaqqmmm	offre — offre	{"campaign_id":134,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-27 07:52:37	2026-11-27 07:52:37
630	App\\Models\\Client	31	campaign	aaqqmmm	vvvvv — vvvvvvv	{"campaign_id":133,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-27 08:08:48	2026-11-27 08:08:48
631	App\\Models\\Client	32	campaign	aaqqmmm	vvvvv — vvvvvvv	{"campaign_id":133,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-27 08:08:54	2026-11-27 08:08:54
632	App\\Models\\Client	31	campaign	aaqqmmm	ooooo — jjjjj	{"campaign_id":132,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-27 08:10:12	2026-11-27 08:10:12
633	App\\Models\\Client	32	campaign	aaqqmmm	ooooo — jjjjj	{"campaign_id":132,"campaign_type":"review","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-27 08:10:18	2026-11-27 08:10:18
634	App\\Models\\Client	31	campaign	Bamboo	fffff — jjjjjj	{"campaign_id":131,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7glYzHvJeiS8r4vW4nPYGkBRvycMT77wRfApKgVN.jpg","card_id":"38"}	\N	2026-11-27 08:15:12	2026-11-27 08:15:12
635	App\\Models\\Client	32	campaign	Bamboo	fffff — jjjjjj	{"campaign_id":131,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/7glYzHvJeiS8r4vW4nPYGkBRvycMT77wRfApKgVN.jpg","card_id":"39"}	\N	2026-11-27 08:15:18	2026-11-27 08:15:18
636	App\\Models\\Client	18	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"23"}	\N	2026-11-27 08:15:24	2026-11-27 08:15:24
637	App\\Models\\Client	19	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"24"}	\N	2026-11-27 08:15:24	2026-11-27 08:15:24
638	App\\Models\\Client	20	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"25"}	\N	2026-11-27 08:15:24	2026-11-27 08:15:24
639	App\\Models\\Client	27	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"32"}	\N	2026-11-27 08:15:24	2026-11-27 08:15:24
640	App\\Models\\Client	21	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"26"}	\N	2026-11-27 08:15:24	2026-11-27 08:15:24
641	App\\Models\\Client	22	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"27"}	\N	2026-11-27 08:15:24	2026-11-27 08:15:24
642	App\\Models\\Client	23	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"28"}	\N	2026-11-27 08:15:25	2026-11-27 08:15:25
643	App\\Models\\Client	24	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"29"}	\N	2026-11-27 08:15:25	2026-11-27 08:15:25
797	App\\Models\\Client	1	stamp_added	nnnnn’ • Tampon ajouté	+1 tampon ajouté sur votre carte.	{"card_id":51,"value":1,"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 10:32:20	2026-11-28 10:32:20
644	App\\Models\\Client	25	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"30"}	\N	2026-11-27 08:15:25	2026-11-27 08:15:25
645	App\\Models\\Client	4	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"21"}	\N	2026-11-27 08:15:25	2026-11-27 08:15:25
646	App\\Models\\Client	26	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"31"}	\N	2026-11-27 08:15:36	2026-11-27 08:15:36
647	App\\Models\\Client	28	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"33"}	\N	2026-11-27 08:15:36	2026-11-27 08:15:36
648	App\\Models\\Client	29	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"34"}	\N	2026-11-27 08:15:36	2026-11-27 08:15:36
649	App\\Models\\Client	30	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"36"}	\N	2026-11-27 08:15:36	2026-11-27 08:15:36
650	App\\Models\\Client	31	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"38"}	\N	2026-11-27 08:15:36	2026-11-27 08:15:36
651	App\\Models\\Client	32	campaign	Bamboo	ggggg — ggggg	{"campaign_id":130,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/j3gEqtORNYbNJW7ESAy1m6fHhHSdqWP5r8HIVLqQ.jpg","card_id":"39"}	\N	2026-11-27 08:15:42	2026-11-27 08:15:42
652	App\\Models\\Client	31	campaign	Bamboo	Promotion A — Promotion A	{"campaign_id":136,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","card_id":"38"}	\N	2026-11-27 08:39:05	2026-11-27 08:39:05
653	App\\Models\\Client	31	campaign	Bamboo	Promotion A — Promotion A	{"campaign_id":136,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","card_id":"38"}	\N	2026-11-27 08:44:15	2026-11-27 08:44:15
654	App\\Models\\Restaurant	29	merchant_new_client	Nouveau client 👋	Atilio a rejoint votre programme de fidélité.	{"restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641"}	\N	2026-11-27 10:08:09	2026-11-27 10:08:09
655	App\\Models\\Client	31	campaign	aaqqmmm	promo B — Promo B	{"campaign_id":137,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/k12xklNxSLTqRWC8dXfz2G8wyY6s4E2rYE2TC9TB.jpg","card_id":"41"}	\N	2026-11-27 10:09:10	2026-11-27 10:09:10
656	App\\Models\\Client	32	campaign	aaqqmmm	promo B — Promo B	{"campaign_id":137,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/k12xklNxSLTqRWC8dXfz2G8wyY6s4E2rYE2TC9TB.jpg","card_id":"42"}	\N	2026-11-27 10:09:15	2026-11-27 10:09:15
657	App\\Models\\Client	6	campaign	aaqqmmm	promo B — Promo B	{"campaign_id":137,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/k12xklNxSLTqRWC8dXfz2G8wyY6s4E2rYE2TC9TB.jpg","card_id":"44"}	\N	2026-11-27 10:09:21	2026-11-27 10:09:21
658	App\\Models\\Client	31	campaign	aaqqmmm	Offre C — Offre C	{"campaign_id":138,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/xyZcBx6tMb7Ai6POuboq88jas0KlVmHpuNiouss9.jpg","card_id":"41"}	\N	2026-11-27 10:10:45	2026-11-27 10:10:45
659	App\\Models\\Client	32	campaign	aaqqmmm	Offre C — Offre C	{"campaign_id":138,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/xyZcBx6tMb7Ai6POuboq88jas0KlVmHpuNiouss9.jpg","card_id":"42"}	\N	2026-11-27 10:10:51	2026-11-27 10:10:51
801	App\\Models\\Client	1	stamp_added	nnnnn’ • Tampon ajouté	+1 tampon ajouté sur votre carte.	{"card_id":51,"value":1,"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 11:40:19	2026-11-28 11:40:19
661	App\\Models\\Client	31	campaign	aaqqmmm	Rappel A — Rappel A	{"campaign_id":139,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"41"}	\N	2026-11-27 10:14:03	2026-11-27 10:14:03
662	App\\Models\\Client	32	campaign	aaqqmmm	Rappel A — Rappel A	{"campaign_id":139,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"42"}	\N	2026-11-27 10:14:08	2026-11-27 10:14:08
660	App\\Models\\Client	6	campaign	aaqqmmm	Offre C — Offre C	{"campaign_id":138,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/xyZcBx6tMb7Ai6POuboq88jas0KlVmHpuNiouss9.jpg","card_id":"44"}	2026-11-27 10:15:08	2026-11-27 10:10:57	2026-11-27 10:15:08
663	App\\Models\\Client	6	campaign	aaqqmmm	Rappel A — Rappel A	{"campaign_id":139,"campaign_type":"reminder","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","card_id":"44"}	2026-11-27 10:15:13	2026-11-27 10:14:14	2026-11-27 10:15:13
664	App\\Models\\Client	31	campaign	aaqqmmm	promo B — Promo B	{"campaign_id":137,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/k12xklNxSLTqRWC8dXfz2G8wyY6s4E2rYE2TC9TB.jpg","card_id":"41"}	\N	2026-11-27 10:15:32	2026-11-27 10:15:32
665	App\\Models\\Client	32	campaign	aaqqmmm	promo B — Promo B	{"campaign_id":137,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/k12xklNxSLTqRWC8dXfz2G8wyY6s4E2rYE2TC9TB.jpg","card_id":"42"}	\N	2026-11-27 10:15:37	2026-11-27 10:15:37
666	App\\Models\\Client	6	campaign	aaqqmmm	promo B — Promo B	{"campaign_id":137,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/k12xklNxSLTqRWC8dXfz2G8wyY6s4E2rYE2TC9TB.jpg","card_id":"44"}	\N	2026-11-27 10:15:43	2026-11-27 10:15:43
667	App\\Models\\Client	31	campaign	aaqqmmm	Annonce A — Annonce A	{"campaign_id":140,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZzpItRy9R72lZPulGvhvMDkxDrFmzmmZrgH1LOP9.jpg","card_id":"41"}	\N	2026-11-27 10:20:34	2026-11-27 10:20:34
668	App\\Models\\Client	32	campaign	aaqqmmm	Annonce A — Annonce A	{"campaign_id":140,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZzpItRy9R72lZPulGvhvMDkxDrFmzmmZrgH1LOP9.jpg","card_id":"42"}	\N	2026-11-27 10:20:40	2026-11-27 10:20:40
669	App\\Models\\Client	6	campaign	aaqqmmm	Annonce A — Annonce A	{"campaign_id":140,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZzpItRy9R72lZPulGvhvMDkxDrFmzmmZrgH1LOP9.jpg","card_id":"44"}	\N	2026-11-27 10:20:46	2026-11-27 10:20:46
670	App\\Models\\Client	31	campaign	aaqqmmm	Annonce B — Annonce B	{"campaign_id":141,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/A9uDUC7pBYkC7MArRyv7XW0Q8N5Xbp2I4Cg95AKg.jpg","card_id":"41"}	\N	2026-11-27 10:21:07	2026-11-27 10:21:07
671	App\\Models\\Client	32	campaign	aaqqmmm	Annonce B — Annonce B	{"campaign_id":141,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/A9uDUC7pBYkC7MArRyv7XW0Q8N5Xbp2I4Cg95AKg.jpg","card_id":"42"}	\N	2026-11-27 10:21:13	2026-11-27 10:21:13
672	App\\Models\\Client	6	campaign	aaqqmmm	Annonce B — Annonce B	{"campaign_id":141,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/A9uDUC7pBYkC7MArRyv7XW0Q8N5Xbp2I4Cg95AKg.jpg","card_id":"44"}	\N	2026-11-27 10:21:13	2026-11-27 10:21:13
673	App\\Models\\Client	31	campaign	aaqqmmm	Annonce C — Annonce C	{"campaign_id":142,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/qP2WBqETWqCm7dhbnTPaOfPz82H0ciWKp9T1SOZg.jpg","card_id":"41"}	\N	2026-11-27 10:21:33	2026-11-27 10:21:33
798	App\\Models\\Restaurant	51	fraud_alert	Action bloquée : Risque de fraude	Plus de 3 scans effectués au cours de la dernière heure pour la carte de ce client. (Client : Othnelio Raphaëlo Kengbo)	{"client_id":1,"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 10:32:51	2026-11-28 10:32:51
799	App\\Models\\Restaurant	51	fraud_alert	Action bloquée : Risque de fraude	Plus de 3 scans effectués au cours de la dernière heure pour la carte de ce client. (Client : Othnelio Raphaëlo Kengbo)	{"client_id":1,"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 10:32:56	2026-11-28 10:32:56
802	App\\Models\\Client	1	reward_unlocked	nnnnn’ • Récompense débloquée 🎁	Récompense débloquée : 1 café offert	{"reward_id":40,"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 11:40:19	2026-11-28 11:40:19
674	App\\Models\\Client	32	campaign	aaqqmmm	Annonce C — Annonce C	{"campaign_id":142,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/qP2WBqETWqCm7dhbnTPaOfPz82H0ciWKp9T1SOZg.jpg","card_id":"42"}	\N	2026-11-27 10:21:39	2026-11-27 10:21:39
675	App\\Models\\Client	6	campaign	aaqqmmm	Annonce C — Annonce C	{"campaign_id":142,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/qP2WBqETWqCm7dhbnTPaOfPz82H0ciWKp9T1SOZg.jpg","card_id":"44"}	\N	2026-11-27 10:21:39	2026-11-27 10:21:39
676	App\\Models\\Restaurant	48	merchant_new_client	Nouveau client 👋	Atilio a rejoint votre programme de fidélité.	{"restaurant_id":"48","restaurant_name":"xxxxxxxxx"}	\N	2026-11-27 10:53:06	2026-11-27 10:53:06
677	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre A — Offre B	{"campaign_id":143,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZEpuV1Nobw30Mw8bQwTpO2rXsRi05TGGSI18okzj.jpg","card_id":"45"}	\N	2026-11-27 10:54:15	2026-11-27 10:54:15
678	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre B — Offre B	{"campaign_id":144,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/2GSIATIJJ2LXB7cTw85Fx7CijqyXQDYCOQTmEdhK.jpg","card_id":"45"}	\N	2026-11-27 10:55:03	2026-11-27 10:55:03
679	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre C — Offre C	{"campaign_id":145,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IuhzuklgkpjVY74b7SbhbFbVQhEOmmQ8YMqZXtnF.jpg","card_id":"45"}	\N	2026-11-27 10:55:23	2026-11-27 10:55:23
680	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre D — Offre B	{"campaign_id":146,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/2kcN0cb8BhhwRkcO2DCQS414Ltt121XTfMzZ3UHh.jpg","card_id":"45"}	\N	2026-11-27 10:56:23	2026-11-27 10:56:23
681	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre E — Offre	{"campaign_id":147,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/pOSSDD9bnSsKC852PmJOwWmoHh8uALgjmIo4Eqsd.jpg","card_id":"45"}	\N	2026-11-27 10:57:35	2026-11-27 10:57:35
682	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre F — Offre F	{"campaign_id":148,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Qdqf1vhzzoRrVbPmO98TdwFUuu85FqC2oe7Svcy5.jpg","card_id":"45"}	\N	2026-11-27 10:58:49	2026-11-27 10:58:49
683	App\\Models\\Client	6	campaign	xxxxxxxxx	offre G — offre	{"campaign_id":149,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/sZVifcZyvR9036hBAsihqdvs4EOZyworzrkiaKfU.jpg","card_id":"45"}	\N	2026-11-27 11:00:34	2026-11-27 11:00:34
684	App\\Models\\Restaurant	48	merchant_new_client	Nouveau client 👋	Akouété a rejoint votre programme de fidélité.	{"restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880"}	\N	2026-11-27 11:01:38	2026-11-27 11:01:38
685	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre H — Offre H	{"campaign_id":150,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Hg3yQXrDULb4L91iUnfSAn3nRiXvvEmR3dZXNFWR.jpg","card_id":"45"}	\N	2026-11-27 11:02:09	2026-11-27 11:02:09
686	App\\Models\\Client	33	campaign	xxxxxxxxx	Offre H — Offre H	{"campaign_id":150,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Hg3yQXrDULb4L91iUnfSAn3nRiXvvEmR3dZXNFWR.jpg","card_id":"46"}	\N	2026-11-27 11:02:21	2026-11-27 11:02:21
687	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre I — Offre I	{"campaign_id":151,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/NeTFDyGKZzlqQrSLPaJfZQNxHPwP6WJtea1VtzP6.jpg","card_id":"45"}	\N	2026-11-27 11:02:44	2026-11-27 11:02:44
688	App\\Models\\Client	33	campaign	xxxxxxxxx	Offre I — Offre I	{"campaign_id":151,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/NeTFDyGKZzlqQrSLPaJfZQNxHPwP6WJtea1VtzP6.jpg","card_id":"46"}	\N	2026-11-27 11:02:56	2026-11-27 11:02:56
800	App\\Models\\Client	1	stamp_added	nnnnn’ • Tampon ajouté	+1 tampon ajouté sur votre carte.	{"card_id":51,"value":1,"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 11:40:14	2026-11-28 11:40:14
690	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo A — Promo A	{"campaign_id":152,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/z1AtTYHadvZdp9xoRFFYnAqQPVUZfcHQA2TZLsIj.jpg","card_id":"46"}	\N	2026-11-27 11:13:03	2026-11-27 11:13:03
691	App\\Models\\Client	6	campaign	xxxxxxxxx	Promi B — Promo B	{"campaign_id":153,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/PlXR6UIKXBfTmEYUYyQriNjZJAvOlrNsM9fws52A.jpg","card_id":"45"}	\N	2026-11-27 11:14:02	2026-11-27 11:14:02
692	App\\Models\\Client	33	campaign	xxxxxxxxx	Promi B — Promo B	{"campaign_id":153,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/PlXR6UIKXBfTmEYUYyQriNjZJAvOlrNsM9fws52A.jpg","card_id":"46"}	\N	2026-11-27 11:14:14	2026-11-27 11:14:14
693	App\\Models\\Client	6	campaign	xxxxxxxxx	Masterclass — Masterclass	{"campaign_id":154,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/PTAwX2ugRax60eAhu9dUm6lQGm6GcMJSDDUYWyDY.jpg","card_id":"45"}	\N	2026-11-27 11:18:14	2026-11-27 11:18:14
694	App\\Models\\Client	33	campaign	xxxxxxxxx	Masterclass — Masterclass	{"campaign_id":154,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/PTAwX2ugRax60eAhu9dUm6lQGm6GcMJSDDUYWyDY.jpg","card_id":"46"}	\N	2026-11-27 11:18:26	2026-11-27 11:18:26
695	App\\Models\\Restaurant	48	merchant_new_client	Nouveau client 👋	Hélène a rejoint votre programme de fidélité.	{"restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880"}	\N	2026-11-27 11:21:51	2026-11-27 11:21:51
696	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo Master — promo	{"campaign_id":155,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/0bZCyK2IiT8ltA6GWtHjyCCz4w0wA36fCTDx2HjF.jpg","card_id":"45"}	\N	2026-11-27 11:23:30	2026-11-27 11:23:30
697	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo Master — promo	{"campaign_id":155,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/0bZCyK2IiT8ltA6GWtHjyCCz4w0wA36fCTDx2HjF.jpg","card_id":"46"}	\N	2026-11-27 11:23:41	2026-11-27 11:23:41
698	App\\Models\\Client	7	campaign	xxxxxxxxx	Promo Master — promo	{"campaign_id":155,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/0bZCyK2IiT8ltA6GWtHjyCCz4w0wA36fCTDx2HjF.jpg","card_id":"47"}	\N	2026-11-27 11:23:47	2026-11-27 11:23:47
699	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo Master — promo	{"campaign_id":155,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/0bZCyK2IiT8ltA6GWtHjyCCz4w0wA36fCTDx2HjF.jpg","card_id":"45"}	\N	2026-11-27 11:59:23	2026-11-27 11:59:23
700	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo Master — promo	{"campaign_id":155,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/0bZCyK2IiT8ltA6GWtHjyCCz4w0wA36fCTDx2HjF.jpg","card_id":"46"}	\N	2026-11-27 11:59:35	2026-11-27 11:59:35
701	App\\Models\\Client	7	campaign	xxxxxxxxx	Promo Master — promo	{"campaign_id":155,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/0bZCyK2IiT8ltA6GWtHjyCCz4w0wA36fCTDx2HjF.jpg","card_id":"47"}	\N	2026-11-27 11:59:40	2026-11-27 11:59:40
702	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre A — Offre B	{"campaign_id":143,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZEpuV1Nobw30Mw8bQwTpO2rXsRi05TGGSI18okzj.jpg","card_id":"45"}	\N	2026-11-27 12:00:25	2026-11-27 12:00:25
703	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre B — Offre B	{"campaign_id":144,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/2GSIATIJJ2LXB7cTw85Fx7CijqyXQDYCOQTmEdhK.jpg","card_id":"45"}	\N	2026-11-27 12:00:34	2026-11-27 12:00:34
704	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre C — Offre C	{"campaign_id":145,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IuhzuklgkpjVY74b7SbhbFbVQhEOmmQ8YMqZXtnF.jpg","card_id":"45"}	\N	2026-11-27 12:00:58	2026-11-27 12:00:58
778	App\\Models\\Client	1	campaign	Boozz 👾	eeeee — eeeeee	{"campaign_id":183,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","card_id":"50"}	\N	2026-11-28 01:22:40	2026-11-28 01:22:40
705	App\\Models\\Client	6	campaign	xxxxxxxxx	special — special	{"campaign_id":156,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fbdiQLqL3xMxzN1RTwoPW8tWhEGR1PF6i0CVlhRy.jpg","card_id":"45"}	\N	2026-11-27 12:10:57	2026-11-27 12:10:57
706	App\\Models\\Client	33	campaign	xxxxxxxxx	special — special	{"campaign_id":156,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fbdiQLqL3xMxzN1RTwoPW8tWhEGR1PF6i0CVlhRy.jpg","card_id":"46"}	\N	2026-11-27 12:11:03	2026-11-27 12:11:03
707	App\\Models\\Client	7	campaign	xxxxxxxxx	special — special	{"campaign_id":156,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fbdiQLqL3xMxzN1RTwoPW8tWhEGR1PF6i0CVlhRy.jpg","card_id":"47"}	\N	2026-11-27 12:11:09	2026-11-27 12:11:09
708	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre A — Offre B	{"campaign_id":143,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZEpuV1Nobw30Mw8bQwTpO2rXsRi05TGGSI18okzj.jpg","card_id":"45"}	\N	2026-11-27 12:11:44	2026-11-27 12:11:44
689	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo A — Promo A	{"campaign_id":152,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/z1AtTYHadvZdp9xoRFFYnAqQPVUZfcHQA2TZLsIj.jpg","card_id":"45"}	2026-11-27 12:12:10	2026-11-27 11:12:45	2026-11-27 12:12:10
709	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre B — Offre B	{"campaign_id":144,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/2GSIATIJJ2LXB7cTw85Fx7CijqyXQDYCOQTmEdhK.jpg","card_id":"45"}	\N	2026-11-27 12:14:02	2026-11-27 12:14:02
710	App\\Models\\Client	6	campaign	xxxxxxxxx	Offre C — Offre C	{"campaign_id":145,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IuhzuklgkpjVY74b7SbhbFbVQhEOmmQ8YMqZXtnF.jpg","card_id":"45"}	\N	2026-11-27 12:15:47	2026-11-27 12:15:47
711	App\\Models\\Client	33	campaign	xxxxxxxxx	seul — 😚☺️☺️☺️☺️☺️	{"campaign_id":157,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/D5w7i5qZiWtoS7xVkJCo2mI8X0oiz2lwsXrJQ1eG.jpg","card_id":"46"}	\N	2026-11-27 12:20:08	2026-11-27 12:20:08
712	App\\Models\\Client	33	campaign	xxxxxxxxx	222222 — 222222	{"campaign_id":158,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/UrVJrWfDyHVEYYtoGyBdfmX5U9sUKKE6qGXywKDf.jpg","card_id":"46"}	\N	2026-11-27 12:20:40	2026-11-27 12:20:40
713	App\\Models\\Client	33	campaign	xxxxxxxxx	444444 — 4444444	{"campaign_id":159,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/lgCjcr5di0mOJQTraWv0WKBxPpkmQ0oNvBzSu9Ik.jpg","card_id":"46"}	\N	2026-11-27 12:21:25	2026-11-27 12:21:25
714	App\\Models\\Client	7	campaign	xxxxxxxxx	222222 — 222222	{"campaign_id":160,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/r0ww0CAp03ziZMrnSQGalDGHlxaiqJSYdEtdNweZ.jpg","card_id":"47"}	\N	2026-11-27 12:23:46	2026-11-27 12:23:46
715	App\\Models\\Client	7	campaign	xxxxxxxxx	4444 — 444444	{"campaign_id":161,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fYV7bV0eoOftSD2vJ3Y0BC5M6mR75sb8H81GgR4e.jpg","card_id":"47"}	\N	2026-11-27 12:24:36	2026-11-27 12:24:36
716	App\\Models\\Client	7	proximity_alert	Papiro • C'est l'heure de votre pause ! ☕	Faites une halte chez nous et débloquez votre prochaine récompense.	{"type":"proximity_alert","restaurant_id":"1","restaurant_name":"Papiro","card_id":"14","distance_m":1}	\N	2026-11-27 12:25:53	2026-11-27 12:25:53
717	App\\Models\\Client	7	campaign	xxxxxxxxx	666666666 — 666666666	{"campaign_id":162,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/wMMKjFw6HcqdIGg8e1EHxYVJXZaHvpLStRxE0syk.jpg","card_id":"47"}	\N	2026-11-27 12:26:39	2026-11-27 12:26:39
718	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo A — Promo A	{"campaign_id":163,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/rt4bZH5Sd5xjduxNmdOg0OsQIrORsLHExRJFO9h3.jpg","card_id":"45"}	\N	2026-11-27 12:28:36	2026-11-27 12:28:36
794	App\\Models\\Restaurant	51	merchant_new_client	Nouveau client 👋	Othnelio a rejoint votre programme de fidélité.	{"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 10:29:17	2026-11-28 10:29:17
719	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo A — Promo A	{"campaign_id":163,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/rt4bZH5Sd5xjduxNmdOg0OsQIrORsLHExRJFO9h3.jpg","card_id":"46"}	\N	2026-11-27 12:28:48	2026-11-27 12:28:48
720	App\\Models\\Client	7	campaign	xxxxxxxxx	Promo A — Promo A	{"campaign_id":163,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/rt4bZH5Sd5xjduxNmdOg0OsQIrORsLHExRJFO9h3.jpg","card_id":"47"}	\N	2026-11-27 12:28:54	2026-11-27 12:28:54
721	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo B — Promo B	{"campaign_id":164,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IsLDOvu6vOYttR4FomIZND8AJ6ARJrdGL9Bnnjnb.jpg","card_id":"45"}	\N	2026-11-27 12:29:05	2026-11-27 12:29:05
722	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo B — Promo B	{"campaign_id":164,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IsLDOvu6vOYttR4FomIZND8AJ6ARJrdGL9Bnnjnb.jpg","card_id":"46"}	\N	2026-11-27 12:29:16	2026-11-27 12:29:16
723	App\\Models\\Client	7	campaign	xxxxxxxxx	Promo B — Promo B	{"campaign_id":164,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/IsLDOvu6vOYttR4FomIZND8AJ6ARJrdGL9Bnnjnb.jpg","card_id":"47"}	\N	2026-11-27 12:29:22	2026-11-27 12:29:22
724	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo Atilio — Promo Atilio	{"campaign_id":165,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/n3YKTjtFUxeQQG3Ni407E2cN9uuGfhj6NoZJ7N7O.jpg","card_id":"45"}	\N	2026-11-27 12:31:00	2026-11-27 12:31:00
725	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo Atilio — Promo Atilio	{"campaign_id":165,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/n3YKTjtFUxeQQG3Ni407E2cN9uuGfhj6NoZJ7N7O.jpg","card_id":"46"}	\N	2026-11-27 12:31:12	2026-11-27 12:31:12
726	App\\Models\\Client	7	campaign	xxxxxxxxx	Promo Atilio — Promo Atilio	{"campaign_id":165,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/n3YKTjtFUxeQQG3Ni407E2cN9uuGfhj6NoZJ7N7O.jpg","card_id":"47"}	\N	2026-11-27 12:31:18	2026-11-27 12:31:18
727	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo Atilio seul — Promo Atilio seul	{"campaign_id":166,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/ZeQeL7IkfT8Wr7KElSeRfLE4ZcuTyqsHjtmR78ZJ.jpg","card_id":"45"}	\N	2026-11-27 12:31:38	2026-11-27 12:31:38
728	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo C — Promo C	{"campaign_id":167,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/U3nxZZnBEAi8lHY3zurUTrtYFLUrDhhrQaRNH5KR.jpg","card_id":"45"}	\N	2026-11-27 12:32:02	2026-11-27 12:32:02
729	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo C — Promo C	{"campaign_id":167,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/U3nxZZnBEAi8lHY3zurUTrtYFLUrDhhrQaRNH5KR.jpg","card_id":"46"}	\N	2026-11-27 12:32:13	2026-11-27 12:32:13
730	App\\Models\\Client	7	campaign	xxxxxxxxx	Promo C — Promo C	{"campaign_id":167,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/U3nxZZnBEAi8lHY3zurUTrtYFLUrDhhrQaRNH5KR.jpg","card_id":"47"}	\N	2026-11-27 12:32:18	2026-11-27 12:32:18
731	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo D — Promo D	{"campaign_id":168,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/HCEVTqdTxYKJMeTxvljqLCmecfMuSOI3RYh9Ftcn.jpg","card_id":"45"}	\N	2026-11-27 12:32:30	2026-11-27 12:32:30
732	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo D — Promo D	{"campaign_id":168,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/HCEVTqdTxYKJMeTxvljqLCmecfMuSOI3RYh9Ftcn.jpg","card_id":"46"}	\N	2026-11-27 12:32:41	2026-11-27 12:32:41
733	App\\Models\\Client	7	campaign	xxxxxxxxx	Promo D — Promo D	{"campaign_id":168,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/HCEVTqdTxYKJMeTxvljqLCmecfMuSOI3RYh9Ftcn.jpg","card_id":"47"}	\N	2026-11-27 12:32:46	2026-11-27 12:32:46
795	App\\Models\\Client	1	stamp_added	nnnnn’ • Tampon ajouté	+1 tampon ajouté sur votre carte.	{"card_id":51,"value":1,"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 10:30:15	2026-11-28 10:30:15
734	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo F — Promo F	{"campaign_id":169,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/g9GBShQyMj8SNhSmkoOBs0qNjMpgjL6w9hDwZF3g.jpg","card_id":"45"}	\N	2026-11-27 12:32:57	2026-11-27 12:32:57
735	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo F — Promo F	{"campaign_id":169,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/g9GBShQyMj8SNhSmkoOBs0qNjMpgjL6w9hDwZF3g.jpg","card_id":"46"}	\N	2026-11-27 12:33:09	2026-11-27 12:33:09
736	App\\Models\\Client	7	campaign	xxxxxxxxx	Promo F — Promo F	{"campaign_id":169,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/g9GBShQyMj8SNhSmkoOBs0qNjMpgjL6w9hDwZF3g.jpg","card_id":"47"}	\N	2026-11-27 12:33:14	2026-11-27 12:33:14
737	App\\Models\\Client	6	campaign	xxxxxxxxx	ati seul — trttt	{"campaign_id":170,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/UGYB0X1TYVWw5ZCdvNiPBLF2RPTxP2pTQhyx7gam.jpg","card_id":"45"}	\N	2026-11-27 12:35:41	2026-11-27 12:35:41
738	App\\Models\\Client	33	campaign	xxxxxxxxx	ati seul — trttt	{"campaign_id":170,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/UGYB0X1TYVWw5ZCdvNiPBLF2RPTxP2pTQhyx7gam.jpg","card_id":"46"}	\N	2026-11-27 12:35:53	2026-11-27 12:35:53
739	App\\Models\\Client	7	campaign	xxxxxxxxx	ati seul — trttt	{"campaign_id":170,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/UGYB0X1TYVWw5ZCdvNiPBLF2RPTxP2pTQhyx7gam.jpg","card_id":"47"}	\N	2026-11-27 12:35:58	2026-11-27 12:35:58
740	App\\Models\\Client	6	campaign	xxxxxxxxx	Promo D 2 — Promo D 2	{"campaign_id":171,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Uq8J0pX5z2awCgnX8PGOr3xoh3LDBtscpCBGtHB0.jpg","card_id":"45"}	\N	2026-11-27 12:37:37	2026-11-27 12:37:37
741	App\\Models\\Client	33	campaign	xxxxxxxxx	Promo D1 — Promo D1	{"campaign_id":172,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/vaUD2VQunBbqaQUWzq7hwp8cF58mKsSFP1PgHrsL.jpg","card_id":"46"}	\N	2026-11-27 12:38:04	2026-11-27 12:38:04
742	App\\Models\\Client	6	campaign	xxxxxxxxx	Tous promo — Tous promo	{"campaign_id":173,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/GxHahhw4h6ILpNk3unhYV9zx31qQTFbWvyRau494.jpg","card_id":"45"}	\N	2026-11-27 12:38:48	2026-11-27 12:38:48
743	App\\Models\\Client	33	campaign	xxxxxxxxx	Tous promo — Tous promo	{"campaign_id":173,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/GxHahhw4h6ILpNk3unhYV9zx31qQTFbWvyRau494.jpg","card_id":"46"}	\N	2026-11-27 12:39:00	2026-11-27 12:39:00
744	App\\Models\\Client	7	campaign	xxxxxxxxx	Tous promo — Tous promo	{"campaign_id":173,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/GxHahhw4h6ILpNk3unhYV9zx31qQTFbWvyRau494.jpg","card_id":"47"}	\N	2026-11-27 12:39:06	2026-11-27 12:39:06
745	App\\Models\\Client	6	campaign	xxxxxxxxx	Reveil — reveil	{"campaign_id":174,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/CT0Z7iZ8sU0bAub50RBcLXkfjyj1Jff32nJ2jUks.jpg","card_id":"45"}	\N	2026-11-27 14:17:33	2026-11-27 14:17:33
746	App\\Models\\Client	33	campaign	xxxxxxxxx	Reveil — reveil	{"campaign_id":174,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/CT0Z7iZ8sU0bAub50RBcLXkfjyj1Jff32nJ2jUks.jpg","card_id":"46"}	\N	2026-11-27 14:17:50	2026-11-27 14:17:50
747	App\\Models\\Client	7	campaign	xxxxxxxxx	Reveil — reveil	{"campaign_id":174,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/CT0Z7iZ8sU0bAub50RBcLXkfjyj1Jff32nJ2jUks.jpg","card_id":"47"}	\N	2026-11-27 14:17:56	2026-11-27 14:17:56
748	App\\Models\\Client	6	campaign	xxxxxxxxx	Reveil — reveil	{"campaign_id":174,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/CT0Z7iZ8sU0bAub50RBcLXkfjyj1Jff32nJ2jUks.jpg","card_id":"45"}	\N	2026-11-27 18:25:56	2026-11-27 18:25:56
796	App\\Models\\Client	1	stamp_added	nnnnn’ • Tampon ajouté	+1 tampon ajouté sur votre carte.	{"card_id":51,"value":1,"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 10:31:59	2026-11-28 10:31:59
749	App\\Models\\Client	33	campaign	xxxxxxxxx	Reveil — reveil	{"campaign_id":174,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/CT0Z7iZ8sU0bAub50RBcLXkfjyj1Jff32nJ2jUks.jpg","card_id":"46"}	\N	2026-11-27 18:26:13	2026-11-27 18:26:13
750	App\\Models\\Client	7	campaign	xxxxxxxxx	Reveil — reveil	{"campaign_id":174,"campaign_type":"promotion","restaurant_id":"48","restaurant_name":"xxxxxxxxx","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/CT0Z7iZ8sU0bAub50RBcLXkfjyj1Jff32nJ2jUks.jpg","card_id":"47"}	\N	2026-11-27 18:26:19	2026-11-27 18:26:19
751	App\\Models\\Client	31	campaign	aaqqmmm	ooooo — aaaaa	{"campaign_id":175,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/JTW0TjinGGKkOI39YjA7KJQwIOvbCR7IW7WoyGwi.png","card_id":"41"}	\N	2026-11-27 22:45:13	2026-11-27 22:45:13
752	App\\Models\\Client	32	campaign	aaqqmmm	ooooo — aaaaa	{"campaign_id":175,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/JTW0TjinGGKkOI39YjA7KJQwIOvbCR7IW7WoyGwi.png","card_id":"42"}	\N	2026-11-27 22:45:25	2026-11-27 22:45:25
753	App\\Models\\Client	6	campaign	aaqqmmm	ooooo — aaaaa	{"campaign_id":175,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/JTW0TjinGGKkOI39YjA7KJQwIOvbCR7IW7WoyGwi.png","card_id":"44"}	\N	2026-11-27 22:45:25	2026-11-27 22:45:25
754	App\\Models\\Client	32	campaign	aaqqmmm	ooo — iiii	{"campaign_id":176,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/2MlRQ05ZAYjv50DYFPKcsbUm1jOjqrDfqotapGTo.jpg","card_id":"42"}	\N	2026-11-27 22:46:00	2026-11-27 22:46:00
755	App\\Models\\Client	6	campaign	aaqqmmm	ooo — iiii	{"campaign_id":176,"campaign_type":"promotion","restaurant_id":"29","restaurant_name":"aaqqmmm","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/2MlRQ05ZAYjv50DYFPKcsbUm1jOjqrDfqotapGTo.jpg","card_id":"44"}	\N	2026-11-27 22:46:00	2026-11-27 22:46:00
756	App\\Models\\Restaurant	50	merchant_new_client	Nouveau client 👋	Bella a rejoint votre programme de fidélité.	{"restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124"}	\N	2026-11-27 23:49:33	2026-11-27 23:49:33
757	App\\Models\\Restaurant	50	merchant_new_client	Nouveau client 👋	Médard a rejoint votre programme de fidélité.	{"restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124"}	\N	2026-11-28 00:08:47	2026-11-28 00:08:47
758	App\\Models\\Client	31	campaign	Boozz 👾	Offre A — Offre A	{"campaign_id":177,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/wbKVOzG69Jv2b3izOGjhez9stvLJUGQsixQfLfKX.png","card_id":"48"}	\N	2026-11-28 00:48:14	2026-11-28 00:48:14
759	App\\Models\\Client	35	campaign	Boozz 👾	Offre A — Offre A	{"campaign_id":177,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/wbKVOzG69Jv2b3izOGjhez9stvLJUGQsixQfLfKX.png","card_id":"49"}	2026-11-28 00:52:54	2026-11-28 00:48:32	2026-11-28 00:52:54
760	App\\Models\\Client	31	campaign	Boozz 👾	Offre B — Offfee B	{"campaign_id":178,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/h8LU1A2Vv1W0sOMOBmK6FZSx8w8UWsgBt3DZZqvI.png","card_id":"48"}	\N	2026-11-28 00:53:51	2026-11-28 00:53:51
761	App\\Models\\Client	35	campaign	Boozz 👾	Offre B — Offfee B	{"campaign_id":178,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/h8LU1A2Vv1W0sOMOBmK6FZSx8w8UWsgBt3DZZqvI.png","card_id":"49"}	2026-11-28 00:55:23	2026-11-28 00:53:57	2026-11-28 00:55:23
762	App\\Models\\Client	31	campaign	Boozz 👾	Offre C — Offre C	{"campaign_id":179,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Dkbma7C5CeoiWx6Sh5yCWKeMYTEpbYzvJQwbLRMg.png","card_id":"48"}	\N	2026-11-28 00:57:09	2026-11-28 00:57:09
763	App\\Models\\Client	35	campaign	Boozz 👾	Offre C — Offre C	{"campaign_id":179,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Dkbma7C5CeoiWx6Sh5yCWKeMYTEpbYzvJQwbLRMg.png","card_id":"49"}	2026-11-28 01:00:56	2026-11-28 00:57:15	2026-11-28 01:00:56
764	App\\Models\\Client	31	campaign	Boozz 👾	Offre A — Offre A	{"campaign_id":177,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/wbKVOzG69Jv2b3izOGjhez9stvLJUGQsixQfLfKX.png","card_id":"48"}	\N	2026-11-28 01:13:51	2026-11-28 01:13:51
765	App\\Models\\Client	35	campaign	Boozz 👾	Offre A — Offre A	{"campaign_id":177,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/wbKVOzG69Jv2b3izOGjhez9stvLJUGQsixQfLfKX.png","card_id":"49"}	\N	2026-11-28 01:13:51	2026-11-28 01:13:51
766	App\\Models\\Restaurant	50	merchant_new_client	Nouveau client 👋	Othnelio a rejoint votre programme de fidélité.	{"restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124"}	\N	2026-11-28 01:14:22	2026-11-28 01:14:22
767	App\\Models\\Client	31	campaign	Boozz 👾	aaa — aaaa	{"campaign_id":180,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fXuQw9XYGNFQabJH78YevfWZb1aT8QVd8Xz5Ki7N.png","card_id":"48"}	\N	2026-11-28 01:15:18	2026-11-28 01:15:18
768	App\\Models\\Client	35	campaign	Boozz 👾	aaa — aaaa	{"campaign_id":180,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fXuQw9XYGNFQabJH78YevfWZb1aT8QVd8Xz5Ki7N.png","card_id":"49"}	\N	2026-11-28 01:15:18	2026-11-28 01:15:18
769	App\\Models\\Client	1	campaign	Boozz 👾	aaa — aaaa	{"campaign_id":180,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fXuQw9XYGNFQabJH78YevfWZb1aT8QVd8Xz5Ki7N.png","card_id":"50"}	\N	2026-11-28 01:15:18	2026-11-28 01:15:18
770	App\\Models\\Client	31	campaign	Boozz 👾	BBBB — BBBBB	{"campaign_id":181,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/w3E35I6DFBw4kjXcN6IzR0CBTwWoCUyQw7gtrZAu.png","card_id":"48"}	\N	2026-11-28 01:16:27	2026-11-28 01:16:27
771	App\\Models\\Client	35	campaign	Boozz 👾	BBBB — BBBBB	{"campaign_id":181,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/w3E35I6DFBw4kjXcN6IzR0CBTwWoCUyQw7gtrZAu.png","card_id":"49"}	\N	2026-11-28 01:16:27	2026-11-28 01:16:27
772	App\\Models\\Client	1	campaign	Boozz 👾	BBBB — BBBBB	{"campaign_id":181,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/w3E35I6DFBw4kjXcN6IzR0CBTwWoCUyQw7gtrZAu.png","card_id":"50"}	\N	2026-11-28 01:16:27	2026-11-28 01:16:27
773	App\\Models\\Client	31	campaign	Boozz 👾	DDDD — DDDD	{"campaign_id":182,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/woOres2dgXjX4ZP5VF3nUXmeqyikhTRDqtzswFDW.png","card_id":"48"}	\N	2026-11-28 01:17:24	2026-11-28 01:17:24
774	App\\Models\\Client	35	campaign	Boozz 👾	DDDD — DDDD	{"campaign_id":182,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/woOres2dgXjX4ZP5VF3nUXmeqyikhTRDqtzswFDW.png","card_id":"49"}	\N	2026-11-28 01:17:24	2026-11-28 01:17:24
775	App\\Models\\Client	1	campaign	Boozz 👾	DDDD — DDDD	{"campaign_id":182,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/woOres2dgXjX4ZP5VF3nUXmeqyikhTRDqtzswFDW.png","card_id":"50"}	\N	2026-11-28 01:17:24	2026-11-28 01:17:24
776	App\\Models\\Client	31	campaign	Boozz 👾	eeeee — eeeeee	{"campaign_id":183,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","card_id":"48"}	\N	2026-11-28 01:22:40	2026-11-28 01:22:40
777	App\\Models\\Client	35	campaign	Boozz 👾	eeeee — eeeeee	{"campaign_id":183,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","card_id":"49"}	\N	2026-11-28 01:22:40	2026-11-28 01:22:40
779	App\\Models\\Client	31	campaign	Boozz 👾	fFDFFF — FFFF	{"campaign_id":184,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Mlj6mXOIJReFX7H285StrOrAmnR1yAWQDuDMMGIf.png","card_id":"48"}	\N	2026-11-28 01:23:10	2026-11-28 01:23:10
780	App\\Models\\Client	35	campaign	Boozz 👾	fFDFFF — FFFF	{"campaign_id":184,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Mlj6mXOIJReFX7H285StrOrAmnR1yAWQDuDMMGIf.png","card_id":"49"}	\N	2026-11-28 01:23:10	2026-11-28 01:23:10
781	App\\Models\\Client	1	campaign	Boozz 👾	fFDFFF — FFFF	{"campaign_id":184,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/Mlj6mXOIJReFX7H285StrOrAmnR1yAWQDuDMMGIf.png","card_id":"50"}	\N	2026-11-28 01:23:10	2026-11-28 01:23:10
782	App\\Models\\Client	31	campaign	Boozz 👾	aaa — aaaa	{"campaign_id":180,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fXuQw9XYGNFQabJH78YevfWZb1aT8QVd8Xz5Ki7N.png","card_id":"48"}	\N	2026-11-28 01:25:43	2026-11-28 01:25:43
783	App\\Models\\Client	35	campaign	Boozz 👾	aaa — aaaa	{"campaign_id":180,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fXuQw9XYGNFQabJH78YevfWZb1aT8QVd8Xz5Ki7N.png","card_id":"49"}	\N	2026-11-28 01:25:43	2026-11-28 01:25:43
784	App\\Models\\Client	1	campaign	Boozz 👾	aaa — aaaa	{"campaign_id":180,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/fXuQw9XYGNFQabJH78YevfWZb1aT8QVd8Xz5Ki7N.png","card_id":"50"}	\N	2026-11-28 01:25:44	2026-11-28 01:25:44
785	App\\Models\\Client	31	campaign	Boozz 👾	111111 — 1111111	{"campaign_id":185,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/bidAODTnNoXsVFCZOvTtWv7WgHxa3ixAf8gjri6t.png","card_id":"48"}	\N	2026-11-28 01:26:10	2026-11-28 01:26:10
786	App\\Models\\Client	35	campaign	Boozz 👾	111111 — 1111111	{"campaign_id":185,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/bidAODTnNoXsVFCZOvTtWv7WgHxa3ixAf8gjri6t.png","card_id":"49"}	\N	2026-11-28 01:26:10	2026-11-28 01:26:10
787	App\\Models\\Client	1	campaign	Boozz 👾	111111 — 1111111	{"campaign_id":185,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/bidAODTnNoXsVFCZOvTtWv7WgHxa3ixAf8gjri6t.png","card_id":"50"}	\N	2026-11-28 01:26:10	2026-11-28 01:26:10
788	App\\Models\\Client	31	campaign	Boozz 👾	DDDD — DDDD	{"campaign_id":182,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/woOres2dgXjX4ZP5VF3nUXmeqyikhTRDqtzswFDW.png","card_id":"48"}	\N	2026-11-28 01:28:37	2026-11-28 01:28:37
789	App\\Models\\Client	35	campaign	Boozz 👾	DDDD — DDDD	{"campaign_id":182,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/woOres2dgXjX4ZP5VF3nUXmeqyikhTRDqtzswFDW.png","card_id":"49"}	\N	2026-11-28 01:28:37	2026-11-28 01:28:37
790	App\\Models\\Client	1	campaign	Boozz 👾	DDDD — DDDD	{"campaign_id":182,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/woOres2dgXjX4ZP5VF3nUXmeqyikhTRDqtzswFDW.png","card_id":"50"}	\N	2026-11-28 01:28:37	2026-11-28 01:28:37
791	App\\Models\\Client	31	campaign	Boozz 👾	Offre speciale ce matin — Venez chez nous !!!	{"campaign_id":186,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/GVA7MHOZnjJbmphSJqunPGs4kEhpTO2cAxDvjGjK.png","card_id":"48"}	\N	2026-11-28 10:06:29	2026-11-28 10:06:29
792	App\\Models\\Client	35	campaign	Boozz 👾	Offre speciale ce matin — Venez chez nous !!!	{"campaign_id":186,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/GVA7MHOZnjJbmphSJqunPGs4kEhpTO2cAxDvjGjK.png","card_id":"49"}	\N	2026-11-28 10:06:29	2026-11-28 10:06:29
793	App\\Models\\Client	1	campaign	Boozz 👾	Offre speciale ce matin — Venez chez nous !!!	{"campaign_id":186,"campaign_type":"promotion","restaurant_id":"50","restaurant_name":"Boozz \\ud83d\\udc7e","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/GVA7MHOZnjJbmphSJqunPGs4kEhpTO2cAxDvjGjK.png","card_id":"50"}	\N	2026-11-28 10:06:29	2026-11-28 10:06:29
803	App\\Models\\Restaurant	28	merchant_new_client	Nouveau client 👋	Othnelio a rejoint votre programme de fidélité.	{"restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"http:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/api\\/media\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402"}	\N	2026-11-28 12:19:36	2026-11-28 12:19:36
804	App\\Models\\Client	18	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"23"}	\N	2026-11-28 12:20:41	2026-11-28 12:20:41
805	App\\Models\\Client	19	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"24"}	\N	2026-11-28 12:20:41	2026-11-28 12:20:41
806	App\\Models\\Client	20	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"25"}	\N	2026-11-28 12:20:42	2026-11-28 12:20:42
807	App\\Models\\Client	27	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"32"}	\N	2026-11-28 12:20:42	2026-11-28 12:20:42
808	App\\Models\\Client	21	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"26"}	\N	2026-11-28 12:20:42	2026-11-28 12:20:42
809	App\\Models\\Client	22	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"27"}	\N	2026-11-28 12:20:42	2026-11-28 12:20:42
810	App\\Models\\Client	23	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"28"}	\N	2026-11-28 12:20:42	2026-11-28 12:20:42
811	App\\Models\\Client	24	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"29"}	\N	2026-11-28 12:20:42	2026-11-28 12:20:42
812	App\\Models\\Client	25	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"30"}	\N	2026-11-28 12:20:42	2026-11-28 12:20:42
813	App\\Models\\Client	4	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"21"}	\N	2026-11-28 12:20:42	2026-11-28 12:20:42
814	App\\Models\\Client	26	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"31"}	\N	2026-11-28 12:20:54	2026-11-28 12:20:54
815	App\\Models\\Client	28	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"33"}	\N	2026-11-28 12:20:54	2026-11-28 12:20:54
816	App\\Models\\Client	29	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"34"}	\N	2026-11-28 12:20:54	2026-11-28 12:20:54
817	App\\Models\\Client	30	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"36"}	\N	2026-11-28 12:20:54	2026-11-28 12:20:54
818	App\\Models\\Client	1	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"52"}	\N	2026-11-28 12:20:54	2026-11-28 12:20:54
819	App\\Models\\Client	31	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"38"}	\N	2026-11-28 12:21:00	2026-11-28 12:21:00
820	App\\Models\\Client	32	campaign	Bamboo	Promo — Promo	{"campaign_id":187,"campaign_type":"promotion","restaurant_id":"28","restaurant_name":"Bamboo","restaurant_logo":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/logos\\/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402","image_url":"https:\\/\\/distract-buffalo-mockup.ngrok-free.dev\\/storage\\/campaigns\\/45guqnmwDpS564S1P51psVaq9PfTorXpMn4SQ57N.jpg","card_id":"39"}	\N	2026-11-28 12:21:00	2026-11-28 12:21:00
821	App\\Models\\Restaurant	51	merchant_new_client	Nouveau client 👋	Médard a rejoint votre programme de fidélité.	{"restaurant_id":"51","restaurant_name":"nnnnn\\u2019"}	\N	2026-11-28 18:10:45	2026-11-28 18:10:45
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.password_reset_tokens (email, token, created_at) FROM stdin;
\.


--
-- Data for Name: payment_transactions; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.payment_transactions (id, restaurant_subscription_id, fedapay_transaction_id, fedapay_reference, amount_xof, mode, status, raw_payload, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.permissions (id, name, guard_name, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: personal_access_tokens; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.personal_access_tokens (id, tokenable_type, tokenable_id, name, token, abilities, last_used_at, expires_at, created_at, updated_at) FROM stdin;
57	App\\Models\\Restaurant	11	merchant-app	a492c5ef05cdb91c0c3560df551887c0e29c65b147da06ca6c64b3ad6267f5a1	["*"]	2026-09-03 13:42:22	\N	2026-09-03 13:10:25	2026-09-03 13:42:22
96	App\\Models\\Restaurant	1	merchant-app	d9c0b2c6f16e2f3ecfd960b7b3d60bb1728d0c3551aa866a75539d0c644e82de	["*"]	2026-09-08 11:15:08	\N	2026-09-08 11:00:31	2026-09-08 11:15:08
208	App\\Models\\Restaurant	35	merchant-app	c8fb5d57b4e828f002bcae566809b43cec1249e4716a9f589d0a8e1435b83a20	["*"]	\N	\N	2026-10-01 15:03:22	2026-10-01 15:03:22
115	App\\Models\\Restaurant	1	merchant-app	fe99677064482ca33544004a60127f6198db6e9a6c268f6ff3d5bc5228ad09b3	["*"]	2026-09-12 01:36:41	\N	2026-09-11 17:53:17	2026-09-12 01:36:41
210	App\\Models\\Restaurant	32	merchant-app	b38ff5b242ac1b6aa29e66e28339d4fd71fb3ef108ef342823617ac9c66f37dd	["*"]	\N	\N	2026-10-01 15:03:57	2026-10-01 15:03:57
110	App\\Models\\Restaurant	1	merchant-app	caa84a91f0dad41a80a7e821a9d9dadb1a80945da5ce5a0e074146b4a8c4bc27	["*"]	2026-09-09 23:30:14	\N	2026-09-09 23:20:32	2026-09-09 23:30:14
79	App\\Models\\Client	4	mobile-app	4225701d77932ee24d0f53c55c2a8eb55487c0d65bff8acc6f0ae9bf0f69c2e6	["*"]	2026-09-03 23:41:08	\N	2026-09-03 23:30:16	2026-09-03 23:41:08
56	App\\Models\\Client	7	mobile-app	5a8a7690328940e03a97326f073bb824f96865b52a78511c88b3bf0d03c4f525	["*"]	2026-11-13 09:15:57	\N	2026-09-03 10:40:25	2026-11-13 09:15:57
195	App\\Models\\Client	4	mobile-app	c1ffad79f78ef26ac06a115d15b2a69d477613c58eb55b864959395b67d727f1	["*"]	2026-10-04 11:47:30	\N	2026-09-30 20:30:00	2026-10-04 11:47:30
17	App\\Models\\Restaurant	9	merchant-app	bab180a6354ece7187da905a1335b233cec1681f7977be0edcd5c4702c7cf941	["*"]	2026-08-31 20:31:36	\N	2026-08-31 20:23:55	2026-08-31 20:31:36
147	App\\Models\\Restaurant	30	merchant-app	ff9e2b90bd6d2b87ae422357aed602b64d18a9bc2657eee39f0977c23015be68	["*"]	2026-09-28 02:35:08	\N	2026-09-28 02:25:01	2026-09-28 02:35:08
148	App\\Models\\Restaurant	29	merchant-app	73cef0ba0fa7be6ba013b879c5e5107e8f093c5b8575e7e895a14ba491a494d3	["*"]	\N	\N	2026-09-28 02:35:31	2026-09-28 02:35:31
132	App\\Models\\Restaurant	1	merchant-app	0fa7671e082be46b87f132428a5b83c322244f89560ab4e5cee22d4c6f64ee0d	["*"]	2026-09-23 06:38:30	\N	2026-09-23 06:37:59	2026-09-23 06:38:30
109	App\\Models\\Client	4	mobile-app	9ab105edd21fce6a9712be674d426c5bcd8bdf986ee0d59ce30b6978b3cd429d	["*"]	2026-09-09 22:04:38	\N	2026-09-09 22:00:45	2026-09-09 22:04:38
10	App\\Models\\Restaurant	1	merchant-app	2851e37b134025ee1cfee4185c384548c1066f3f2add2b1f24232d2d4a22c43c	["*"]	2026-08-29 23:38:01	\N	2026-08-29 18:47:05	2026-08-29 23:38:01
101	App\\Models\\Restaurant	1	merchant-app	fbafcb3a73c88ec1a5e3aa0bf4fb1f9e5c398500b21cd00d35bc5ffdded209ed	["*"]	2026-09-08 11:56:48	\N	2026-09-08 11:49:23	2026-09-08 11:56:48
113	App\\Models\\Client	4	mobile-app	51a6ff1a19e04b9db9d7eec37334ce1d78cdb4fc8e08428093c137a12e29ce11	["*"]	2026-09-11 16:54:59	\N	2026-09-11 16:03:33	2026-09-11 16:54:59
18	App\\Models\\Restaurant	10	merchant-app	580593ee55af51bd164563594269027dd8318b8728d197442369ecf82b275a11	["*"]	2026-09-01 16:28:51	\N	2026-08-31 22:45:44	2026-09-01 16:28:51
88	App\\Models\\Restaurant	22	merchant-app	cc8a8018c54c782c03cd1d1195dffd06988319fc1c75c95d5b1908219ed58bb0	["*"]	2026-09-05 14:52:02	\N	2026-09-05 14:34:37	2026-09-05 14:52:02
69	App\\Models\\Restaurant	18	merchant-app	3e91d154a59cd5b423302c07b0f9f37456147f7de83e6badd2345e5c483508e3	["*"]	2026-09-03 18:57:05	\N	2026-09-03 18:55:44	2026-09-03 18:57:05
112	App\\Models\\Restaurant	1	merchant-app	7a1ac15151afccc0f0adebe818ec72a8a7f14bd087545f7da602fbd63ebfeff6	["*"]	2026-09-10 18:12:25	\N	2026-09-10 17:10:40	2026-09-10 18:12:25
137	App\\Models\\Restaurant	28	merchant-app	e2582bf430723cb0218f8757323ce5716a0889b09d5a9a787a2427679ddedb91	["*"]	2026-09-24 22:23:55	\N	2026-09-23 22:32:48	2026-09-24 22:23:55
127	App\\Models\\Restaurant	1	merchant-app	17503964f0e3ffc9216e7616625a2200e33be5373709cd15087856924eb4dcdc	["*"]	2026-09-21 21:16:15	\N	2026-09-21 20:03:25	2026-09-21 21:16:15
138	App\\Models\\Client	4	mobile-app	313942dabbdd79c60d6b4eb0a5545feca68679cdd3b571a62a271c9cbc8940a0	["*"]	\N	\N	2026-09-25 18:11:58	2026-09-25 18:11:58
141	App\\Models\\Restaurant	1	merchant-app	b78c376352d3bf448325a0ac325ba9f8385fc742ace92dca54d5769b545d7451	["*"]	2026-09-27 23:43:21	\N	2026-09-27 23:40:31	2026-09-27 23:43:21
139	App\\Models\\Client	4	mobile-app	596c21b138e4412371fc1b4132080a9b0a2899b6158463aaffbd77e9f1020f0b	["*"]	2026-09-25 18:13:14	\N	2026-09-25 18:13:10	2026-09-25 18:13:14
189	App\\Models\\Restaurant	1	merchant-app	312d7f33daa974379f9eda698e776f8da349b7d17e6286dd606300560bb3b75a	["*"]	2026-09-30 01:35:00	\N	2026-09-30 01:33:38	2026-09-30 01:35:00
183	App\\Models\\Client	4	mobile-app	cd107f52ba391d7b586800bccb397a60fd2ef629e5c4acb1f16c633369d3fd01	["*"]	2026-09-29 22:51:27	\N	2026-09-29 22:50:28	2026-09-29 22:51:27
182	App\\Models\\Restaurant	28	merchant-app	91dec01410f4f6530e0bd08931f139cefe8c5ba9dfd02a984937fd8cc91c8bce	["*"]	2026-09-29 21:30:23	\N	2026-09-29 21:30:05	2026-09-29 21:30:23
143	App\\Models\\Restaurant	29	merchant-app	d6a863d9af1154ea5aa7b2643a0b1f0d94ed86b6549eae79238867884691b463	["*"]	\N	\N	2026-09-28 00:36:01	2026-09-28 00:36:01
144	App\\Models\\Restaurant	29	merchant-app	0efdaae85864c8a23deea537f8c5620735c61c0833c5218042ad01adfdc9ec50	["*"]	2026-09-28 02:24:20	\N	2026-09-28 00:40:49	2026-09-28 02:24:20
145	App\\Models\\Restaurant	29	merchant-app	23852e09a85184af422a24686b40970316fc75a6a5caffdf10d873171f8ec1f0	["*"]	\N	\N	2026-09-28 02:24:39	2026-09-28 02:24:39
149	App\\Models\\Restaurant	1	merchant-app	a99c60e9b7af13d434c9ce94978e36a5d43aece3d035fadfef4333e1b2e635e8	["*"]	2026-09-29 21:29:34	\N	2026-09-28 02:36:00	2026-09-29 21:29:34
146	App\\Models\\Restaurant	29	merchant-app	1f56c6291e5e7fcfcc0a74856a8e7b6a533de95378138dcaab96567fcb300057	["*"]	\N	\N	2026-09-28 02:24:52	2026-09-28 02:24:52
184	App\\Models\\Restaurant	1	merchant-app	2d3de7dc5172b9770554c5d0c1bbc27273b656c6b9c89be0209cdc03dffb5f01	["*"]	\N	\N	2026-09-29 22:52:25	2026-09-29 22:52:25
185	App\\Models\\Restaurant	1	merchant-app	2c73389417b8ee5da3704b79dfc8b4334ca081fd40bb3efd90408d55e4edaa06	["*"]	\N	\N	2026-09-29 22:52:33	2026-09-29 22:52:33
186	App\\Models\\Restaurant	1	merchant-app	09468f118895bc84eb68728c074dab546d83f9fc1b4282fc9b82b6b9644bd1c4	["*"]	\N	\N	2026-09-29 22:52:52	2026-09-29 22:52:52
187	App\\Models\\Restaurant	1	merchant-app	83a971a44ca6999a80befab0158437b43c904acde04520724c35acf2e0417e57	["*"]	\N	\N	2026-09-29 22:55:46	2026-09-29 22:55:46
190	App\\Models\\Restaurant	1	merchant-app	3b33429bef92d2fd01904c4369478f266ad6c3dba92591d6bc4ec1aec9c60c74	["*"]	\N	\N	2026-09-30 01:35:19	2026-09-30 01:35:19
32	App\\Models\\Client	6	mobile-app	bdeb35111098adb712cca22850d454d31a1d14b96f0fbfbc1870b4866c03ebcd	["*"]	2026-09-30 21:04:06	\N	2026-09-01 22:41:40	2026-09-30 21:04:06
193	App\\Models\\Client	4	mobile-app	3fc810580804b258e12a7a0cdf272e0587d03e69b0937dd96a24098f5f31249d	["*"]	2026-09-30 20:18:35	\N	2026-09-30 12:24:27	2026-09-30 20:18:35
207	App\\Models\\Restaurant	34	merchant-app	decb0d57089a445ffcf9478f6861d041d406f48447dfcfa902ca6dca58653f75	["*"]	\N	\N	2026-10-01 15:03:14	2026-10-01 15:03:14
209	App\\Models\\Restaurant	32	merchant-app	f2e308830d2a0b5fb8f9d3d4efdfee5990a666861b216312ac4b728d4e28ee89	["*"]	\N	\N	2026-10-01 15:03:33	2026-10-01 15:03:33
211	App\\Models\\Restaurant	32	merchant-app	a63fa41621cd5b69e8c390d76a5c12d1ebf5714e47b419c5a8dcfddc0bf9bca0	["*"]	\N	\N	2026-10-01 15:04:00	2026-10-01 15:04:00
196	App\\Models\\Client	4	mobile-app	eb7e29bbcc84b818a489024169c3c9926abe1b56b612710bd9cb59a9c083ff62	["*"]	2026-09-30 22:29:04	\N	2026-09-30 22:26:23	2026-09-30 22:29:04
212	App\\Models\\Restaurant	14	merchant-app	7e5eba2d1343cb47a5625ef68343945b80dca68b2272c2540170b6b0f9f5b1fc	["*"]	\N	\N	2026-10-01 15:04:16	2026-10-01 15:04:16
239	App\\Models\\Restaurant	19	merchant-app	c9656096bd582651c9a36653ead56e30ca41c6a11842458453dd53a7c79959f0	["*"]	2026-10-06 19:02:39	\N	2026-10-06 18:59:58	2026-10-06 19:02:39
197	App\\Models\\Restaurant	1	merchant-app	da5da9ca19f3fd6e8251c63972bdd7027952645c44745c7a25aa078c6458e5bd	["*"]	2026-09-30 22:40:49	\N	2026-09-30 22:40:29	2026-09-30 22:40:49
213	App\\Models\\Restaurant	36	merchant-app	b2a257b6d726a2a96a3d4102fe414641f38db6b39c1a3d18ca46ceaf2a9b018e	["*"]	2026-10-01 15:32:39	\N	2026-10-01 15:04:39	2026-10-01 15:32:39
199	App\\Models\\Restaurant	1	merchant-app	604dbdc6a81905ca237a589cc8feaff94fb22c711ae489552b48213e87348dff	["*"]	\N	\N	2026-10-01 14:42:27	2026-10-01 14:42:27
200	App\\Models\\Restaurant	29	merchant-app	4210079b5165f564d336de59d7f872e39cf14c86a88b11fcba86f8b47e70bd14	["*"]	\N	\N	2026-10-01 14:42:35	2026-10-01 14:42:35
234	App\\Models\\Restaurant	28	merchant-app	49b647d4b218cf1915481a5a7edbfa47c9a8e14049b7991db51a8275da446a17	["*"]	2026-10-06 20:13:39	\N	2026-10-06 18:09:42	2026-10-06 20:13:39
223	App\\Models\\Client	4	mobile-app	97349083a218d00c236e8c139b68d24de47da8cd83d55e993c5ec05bceb03ac8	["*"]	2026-10-04 11:46:23	\N	2026-10-04 11:40:49	2026-10-04 11:46:23
232	App\\Models\\Restaurant	1	merchant-app	39e2fbff6b8a4661d95176541d00156d503fcf09508bb69380fd2453d94a7b74	["*"]	2026-10-06 17:57:40	\N	2026-10-06 16:06:51	2026-10-06 17:57:40
219	App\\Models\\Client	4	mobile-app	d30f9070e6f9cb1a56f27f5ec3c9bfa1f55ccc33dbeb3cf32f525151c9733f38	["*"]	2026-10-01 17:45:05	\N	2026-10-01 17:35:57	2026-10-01 17:45:05
204	App\\Models\\Restaurant	32	merchant-app	a763c6e9f2ce22133c8b802f2698327077b9a8de88869318c656ea9cecb78663	["*"]	\N	\N	2026-10-01 15:00:21	2026-10-01 15:00:21
205	App\\Models\\Restaurant	33	merchant-app	144d8a35e8fa13d5dde91430a8b2f718ade1a646cdcf0e2b53bc4cf599c146b3	["*"]	\N	\N	2026-10-01 15:00:29	2026-10-01 15:00:29
230	App\\Models\\Restaurant	39	merchant-app	d7c1a95d1b23536b14a43847d75b7af3153114b19d9b4954f88def512900a022	["*"]	2026-10-06 15:57:27	\N	2026-10-06 15:46:04	2026-10-06 15:57:27
235	App\\Models\\Restaurant	1	merchant-app	e0fbc4676c4303771b97cfba4ea21606fbd93e0d79bd4c3985b2d507eb6ed361	["*"]	\N	\N	2026-10-06 18:12:18	2026-10-06 18:12:18
226	App\\Models\\Restaurant	1	merchant-app	2a679a118dffb8b998fed2b2629aa8b57e3441567bf31699b15b9394b47664b3	["*"]	\N	\N	2026-10-06 15:42:56	2026-10-06 15:42:56
227	App\\Models\\Restaurant	1	merchant-app	96114c3c9224aecd07f452373e26528de488cca320bd458db39037270edf9c9e	["*"]	\N	\N	2026-10-06 15:43:14	2026-10-06 15:43:14
228	App\\Models\\Restaurant	1	merchant-app	1e82ae53c688b8d14412ccf14d3ada7f0660985f1b00a7582e66ea89e9a23116	["*"]	\N	\N	2026-10-06 15:44:33	2026-10-06 15:44:33
229	App\\Models\\Restaurant	1	merchant-app	214d0f4926e7c26acb320087c0edd4e07ee0779aed33ad253396e8651cba47b8	["*"]	\N	\N	2026-10-06 15:45:36	2026-10-06 15:45:36
236	App\\Models\\Restaurant	1	merchant-app	53c09672b5cc82ff41138c8710f5740d2018ea0e2b23105606f8557bccbdc9f6	["*"]	2026-10-06 18:58:29	\N	2026-10-06 18:12:50	2026-10-06 18:58:29
237	App\\Models\\Restaurant	1	merchant-app	f73d4acfb49d3c6d13bf67c8706e97af2eb78a4936f32b6841485db64009700e	["*"]	\N	\N	2026-10-06 18:58:45	2026-10-06 18:58:45
238	App\\Models\\Restaurant	1	merchant-app	6fa51c012511b4b5f20e43711addfdad18bf5f5ee367667d6aff0486de758905	["*"]	\N	\N	2026-10-06 18:59:11	2026-10-06 18:59:11
240	App\\Models\\Restaurant	1	merchant-app	37ba599a8c6b7566a24ada229cd28e901ec27092fb069e23abca4a589c08a405	["*"]	\N	\N	2026-10-06 19:01:54	2026-10-06 19:01:54
241	App\\Models\\Restaurant	1	merchant-app	34fd8cef88035ae790744327964a96e5f16487834e0f447a6839a7e340a89d09	["*"]	\N	\N	2026-10-06 19:02:09	2026-10-06 19:02:09
243	App\\Models\\Restaurant	1	merchant-app	f4a4ad8767ab6d479e1c956c9f706fd4ae81414c3374f49f31d56853883b9916	["*"]	\N	\N	2026-10-06 19:08:01	2026-10-06 19:08:01
244	App\\Models\\Restaurant	19	merchant-app	946320db0f53de08dcf266c2e12fe388053bfa3ddebead614dfa1003cb59ae5e	["*"]	\N	\N	2026-10-06 19:08:11	2026-10-06 19:08:11
245	App\\Models\\Restaurant	20	merchant-app	1cfd6883f103eb4e97f337af046fe9da3a2ee89c994f35692bf891859205cd67	["*"]	\N	\N	2026-10-06 19:08:11	2026-10-06 19:08:11
246	App\\Models\\Restaurant	21	merchant-app	b781cc3834551373c19adb072e6d0015839d639028f99b4feb9691a64ad16dac	["*"]	\N	\N	2026-10-06 19:08:12	2026-10-06 19:08:12
247	App\\Models\\Restaurant	28	merchant-app	ee66d90e2dca199443b49382c7de525fed7c86f242e9ddb9c0a22e6ddec4eddf	["*"]	\N	\N	2026-10-06 19:08:12	2026-10-06 19:08:12
248	App\\Models\\Restaurant	1	merchant-app	d2a9dd1539492dfb1074b78b2fef46a0dc488d8e35913d571c7d895ad881e046	["*"]	\N	\N	2026-10-06 19:08:45	2026-10-06 19:08:45
249	App\\Models\\Restaurant	19	merchant-app	b7ca1dbd7d8d5e529161e4c50660167a0fef6b293942bdc96e24cf6edf4cb5ee	["*"]	\N	\N	2026-10-06 19:09:08	2026-10-06 19:09:08
242	App\\Models\\Restaurant	39	merchant-app	bd48f65a6a65d125c3473b7c5ad1f99d678a070f4ce39284706bb50f83c5af12	["*"]	2026-10-06 19:52:01	\N	2026-10-06 19:03:05	2026-10-06 19:52:01
255	App\\Models\\Restaurant	28	merchant-app	cef28c6b644701e2de9bdf584956be17c06ad7a26ea8fa37ba6cd9024654a2ff	["*"]	2026-10-07 20:23:09	\N	2026-10-07 18:15:45	2026-10-07 20:23:09
250	App\\Models\\Restaurant	1	merchant-app	b2c0750c2f544d7c7fa78bc1a04b38307ee82c0afae061099547ec72857a3ee0	["*"]	2026-10-08 16:31:26	\N	2026-10-06 19:53:32	2026-10-08 16:31:26
283	App\\Models\\Restaurant	28	merchant-app	0d52c06a2384eb44d093ca60474f95833ff8550b568b22a2aadf1fed7beeb90b	["*"]	2026-11-26 11:21:25	\N	2026-11-26 11:18:08	2026-11-26 11:21:25
266	App\\Models\\Restaurant	29	merchant-app	53053a166c2e17968858ad74df8492e50644e25bb044984b9d10fbe5427bd595	["*"]	\N	\N	2026-10-23 07:03:20	2026-10-23 07:03:20
251	App\\Models\\Client	16	mobile-app	53e934abba69b54b0a164b4c94a668861d3c2de82540fc1c18ed7865776b047a	["*"]	2026-10-06 20:23:29	\N	2026-10-06 20:13:24	2026-10-06 20:23:29
267	App\\Models\\Restaurant	30	merchant-app	6a6ea98c9397ce3b2bca59f0c58fb220bb9330ff9538baec5ba2c61415990b79	["*"]	\N	\N	2026-10-23 07:03:25	2026-10-23 07:03:25
268	App\\Models\\Restaurant	32	merchant-app	50419b3ac8150cb1000f810edb4cce9f81b6c2639853be35c523a03b47351033	["*"]	\N	\N	2026-10-23 07:03:31	2026-10-23 07:03:31
269	App\\Models\\Restaurant	14	merchant-app	d5f86a8bd891cea7fc9e29fab284b15098ea2dd1887cdf2972d34985d0023d7c	["*"]	\N	\N	2026-10-23 07:03:42	2026-10-23 07:03:42
258	App\\Models\\Restaurant	1	merchant-app	717c95cf453c417cb7acf53cf7dce6306fad63f590a7bed002c823e11cc6051e	["*"]	\N	\N	2026-10-08 16:34:27	2026-10-08 16:34:27
287	App\\Models\\Restaurant	44	merchant-app	1e70ddeb9546b5877b972cd6706674d8856ba7c2600c1b5ee4b47b1774504848	["*"]	2026-11-26 16:44:52	\N	2026-11-26 12:44:19	2026-11-26 16:44:52
253	App\\Models\\Restaurant	40	merchant-app	5b7235d0cc47e6f7bb08e775dd0e48231b1f56e36067d05879df357802459888	["*"]	\N	\N	2026-10-07 18:01:19	2026-10-07 18:01:19
274	App\\Models\\Client	4	mobile-app	d805a242c0b1037a8f24dc01578003e7dfff70d9f98abf65022a22b4e60b0b86	["*"]	2026-11-25 23:25:44	\N	2026-11-25 23:24:10	2026-11-25 23:25:44
254	App\\Models\\Restaurant	40	merchant-app	d95167d2c431f0d5041bd63e67d62158184713a99c684d5d1efcdcced8794afb	["*"]	\N	\N	2026-10-07 18:05:15	2026-10-07 18:05:15
289	App\\Models\\Restaurant	28	merchant-app	cf67a420158da3af7bd62ffb9f4b478e0881c2b8b26ea2de20cab7c5ddb9d24f	["*"]	2026-11-26 13:13:58	\N	2026-11-26 12:58:47	2026-11-26 13:13:58
284	App\\Models\\Restaurant	1	merchant-app	011aade215cb60b2dc1c96b7b846753c7c7960c4d0153e2394ac6fbf72a14049	["*"]	2026-11-26 12:35:10	\N	2026-11-26 11:22:40	2026-11-26 12:35:10
262	App\\Models\\Restaurant	19	merchant-app	36f974c9df16e9db578cf0857e82544dd1e170bc9f4eb35ef668bb35b41cf6eb	["*"]	\N	\N	2026-10-23 07:02:37	2026-10-23 07:02:37
263	App\\Models\\Restaurant	20	merchant-app	9d49e8fd7fd539aa848d55b765b9a27ecbacb2d283df72a19ee361f1f3772cb6	["*"]	\N	\N	2026-10-23 07:02:41	2026-10-23 07:02:41
264	App\\Models\\Restaurant	21	merchant-app	bce1b78417b771d56b5cb21afaf925c0324ed9dfb48687ae6de0a5903b7bba23	["*"]	\N	\N	2026-10-23 07:02:46	2026-10-23 07:02:46
252	App\\Models\\Client	17	mobile-app	a9a7ecfc9701f1de63327812f14ea74fe2169b6b359c17739b0508f00be95efb	["*"]	2026-10-07 20:22:58	\N	2026-10-07 17:40:33	2026-10-07 20:22:58
282	App\\Models\\Client	30	mobile-app	8b08238ea57582b8715bdfe94f268f993f25ff3914b9e0094eb68c11cedc09d2	["*"]	2026-11-26 11:18:49	\N	2026-11-26 11:11:51	2026-11-26 11:18:49
261	App\\Models\\Client	4	mobile-app	eea4897c6afdd360c45061434bf37c4ceca409c88e54658085b914ccf79de38c	["*"]	2026-11-27 08:15:35	\N	2026-10-23 07:00:33	2026-11-27 08:15:35
270	App\\Models\\Restaurant	28	merchant-app	fc8df4bbfede8f1aa9d5da201f805303713aff2c4f13cb3e52869d00aa936dbc	["*"]	2026-11-27 08:15:34	\N	2026-10-23 07:04:35	2026-11-27 08:15:34
272	App\\Models\\Client	4	mobile-app	364b97f40b209a6406a83e364d341d52102f275b1f47abc816c37b2359c9d3bc	["*"]	2026-11-26 13:17:57	\N	2026-11-15 22:57:48	2026-11-26 13:17:57
275	App\\Models\\Restaurant	17	merchant-app	636e869a3891ac3032d2183dc08297fb2de6063d69c2760ca936b5538b1cfabd	["*"]	\N	\N	2026-11-26 09:59:59	2026-11-26 09:59:59
276	App\\Models\\Restaurant	15	merchant-app	e696a0986a3df67b6725af9840394b0743513daf0ca4b3e6e70cd6d3673a3133	["*"]	\N	\N	2026-11-26 10:00:48	2026-11-26 10:00:48
279	App\\Models\\Restaurant	42	merchant-app	2213fbd263d70b21f063127865d17913b12f65d01ad9a3680782c9acbe918c9e	["*"]	2026-11-26 12:40:50	\N	2026-11-26 10:06:07	2026-11-26 12:40:50
277	App\\Models\\Restaurant	41	merchant-app	ace53824b6e639fc0140ff03deab54ca76173581ead17e85a79c9fda7b383ed6	["*"]	\N	\N	2026-11-26 10:02:42	2026-11-26 10:02:42
278	App\\Models\\Restaurant	12	merchant-app	86a5481ead8a0d5625ce998f56cc26e3140d634b6f0ed12128e92f0670b1b5ed	["*"]	\N	\N	2026-11-26 10:03:12	2026-11-26 10:03:12
280	App\\Models\\Restaurant	43	merchant-app	164549ff8334e81e3894bf299d2164851cf012b134b526efa296f0552f64a700	["*"]	\N	\N	2026-11-26 10:31:51	2026-11-26 10:31:51
285	App\\Models\\Client	30	mobile-app	f4bfbb52050c39b583966cdd3a5ec6277460087deed0af3efc30c572a34c6a5f	["*"]	2026-11-26 12:40:52	\N	2026-11-26 11:30:52	2026-11-26 12:40:52
286	App\\Models\\Restaurant	44	merchant-app	7909a345cef6b0e97740eb9a2b1ec009700fd9eb9694c1c07617557ae3ea0d5f	["*"]	2026-11-26 12:43:32	\N	2026-11-26 12:35:46	2026-11-26 12:43:32
288	App\\Models\\Client	31	mobile-app	8f42c13c17d4f6ddd680c4fda85c0d0fee5929b755cc1da2be9f6805ca3eb104	["*"]	2026-11-26 16:44:21	\N	2026-11-26 12:46:22	2026-11-26 16:44:21
273	App\\Models\\Restaurant	28	merchant-app	ebaaa2ce06c70c601778d499b6ce954cf18c72b8da48909105ac2644ee4d4386	["*"]	2026-11-26 13:17:55	\N	2026-11-15 22:58:17	2026-11-26 13:17:55
299	App\\Models\\Restaurant	29	merchant-app	df9b764df8ffaa02f72aa5e061929dbc220a9314af0c108b7cd20405fa83de98	["*"]	2026-11-26 20:33:07	\N	2026-11-26 20:25:48	2026-11-26 20:33:07
297	App\\Models\\Restaurant	29	merchant-app	12bce571996a81bc2f11c14f094f60d464fab049e78f742816169849a6836548	["*"]	2026-11-26 20:24:43	\N	2026-11-26 19:49:44	2026-11-26 20:24:43
290	App\\Models\\Restaurant	28	merchant-app	c0cb6408c4166afd9ebe179eb816ac75f7867c3561b5261138c3cd2f56fe25ef	["*"]	2026-11-26 16:13:26	\N	2026-11-26 13:14:33	2026-11-26 16:13:26
294	App\\Models\\Restaurant	45	merchant-app	9bc96c247cce84bf7aedccc217ec90d6c7c7d8073760c2373be67933231eb35c	["*"]	2026-11-27 11:19:13	\N	2026-11-26 18:35:23	2026-11-27 11:19:13
313	App\\Models\\Restaurant	29	merchant-app	d3a4570921df0fdcc3c93b13f34db1d9d6e162a990f2c6013beb75592f4d1ece	["*"]	2026-11-26 21:23:33	\N	2026-11-26 21:21:43	2026-11-26 21:23:33
317	App\\Models\\Client	31	mobile-app	07fecdee4cf7441e3ed72c1c2aa68a8d43925136470a2a46e64fd71c5e93356e	["*"]	2026-11-26 21:48:19	\N	2026-11-26 21:46:23	2026-11-26 21:48:19
295	App\\Models\\Client	33	mobile-app	ef9e516ae79f8044a1b90cd60a219300b3b88bce385488b83467cf9455a28fff	["*"]	2026-11-27 12:17:48	\N	2026-11-26 18:44:34	2026-11-27 12:17:48
306	App\\Models\\Client	31	mobile-app	4f483a45df011f95d030fbbf53dca2f46c4de18cd6154c483208b8cd8cf1a3aa	["*"]	2026-11-26 20:58:13	\N	2026-11-26 20:57:32	2026-11-26 20:58:13
315	App\\Models\\Restaurant	28	merchant-app	3987daf53743f7540a470b88f0d3de3e16f0fb4e7185074ce8ff1933d0e7a55d	["*"]	2026-11-26 21:34:25	\N	2026-11-26 21:31:26	2026-11-26 21:34:25
312	App\\Models\\Client	32	mobile-app	5ff0478762974061fc4797e6617765dda429712b31e5de611d1df8f3294c4c64	["*"]	2026-11-26 21:22:07	\N	2026-11-26 21:16:55	2026-11-26 21:22:07
307	App\\Models\\Restaurant	29	merchant-app	1c7c36553eb83ecfc15b691fa95a0acfc64aa7c259b65145bf98df8a1d7c23d9	["*"]	2026-11-26 21:04:19	\N	2026-11-26 21:04:09	2026-11-26 21:04:19
292	App\\Models\\Restaurant	28	merchant-app	a06862eb18d535a8112c60f8f25818411023606a62b908617c5636f4dd2effb4	["*"]	2026-11-26 19:43:40	\N	2026-11-26 17:13:27	2026-11-26 19:43:40
302	App\\Models\\Restaurant	29	merchant-app	88b426410b6a30c423661bf059039677aa25b9f42636502c52141861c7c08b1e	["*"]	2026-11-26 20:38:08	\N	2026-11-26 20:36:55	2026-11-26 20:38:08
305	App\\Models\\Client	31	mobile-app	e6c7dfe1cce6c903984d9b5751f69286618ba7d3354e8698f219d196d864d04c	["*"]	2026-11-26 20:54:30	\N	2026-11-26 20:50:09	2026-11-26 20:54:30
293	App\\Models\\Client	31	mobile-app	c61febadc895a5930bc8c6add8bd779417be952f74fa5c06c884643b7d6d3420	["*"]	2026-11-26 19:26:32	\N	2026-11-26 17:17:44	2026-11-26 19:26:32
308	App\\Models\\Restaurant	29	merchant-app	6a1ed4d19f8ff021db8436d0b22816b0c4f4c374cd51c025f3292b442f9643ca	["*"]	2026-11-26 21:06:16	\N	2026-11-26 21:05:57	2026-11-26 21:06:16
298	App\\Models\\Client	31	mobile-app	1427a2263dbd3ec3255df512177c321580d752f884cdbf73c74a7eb9c1069d27	["*"]	2026-11-26 19:53:40	\N	2026-11-26 19:51:53	2026-11-26 19:53:40
291	App\\Models\\Client	32	mobile-app	fae4c277ee2ce44829089036d82aa93718f41209b932d9561280714b27d3c398	["*"]	2026-11-26 16:09:27	\N	2026-11-26 15:46:57	2026-11-26 16:09:27
301	App\\Models\\Client	31	mobile-app	f17c11ed89acd1b2ac54f88b70dc7ab08d7fb56de004f9b847924b162a5efc02	["*"]	2026-11-26 20:42:04	\N	2026-11-26 20:31:53	2026-11-26 20:42:04
296	App\\Models\\Client	31	mobile-app	aa759c77ef4e0ce4d10bb519ff191bcf46c57d24f651fce0229d396ec52f2d31	["*"]	2026-11-26 19:28:28	\N	2026-11-26 19:28:23	2026-11-26 19:28:28
300	App\\Models\\Client	31	mobile-app	3371e9455bebad5d61cf57ab5580d5dcefa649cf5ca9a3358440aecef0a84324	["*"]	2026-11-26 20:27:22	\N	2026-11-26 20:26:25	2026-11-26 20:27:22
304	App\\Models\\Client	31	mobile-app	922895424253535055f0292fb87c9839b5b5dd400f4577cd868524485a842d2a	["*"]	2026-11-26 20:49:13	\N	2026-11-26 20:42:43	2026-11-26 20:49:13
314	App\\Models\\Client	32	mobile-app	36e68a5f52723f5e392791e65acf65714f491eb395a1775790c93df8dd4529cf	["*"]	2026-11-26 21:34:46	\N	2026-11-26 21:30:56	2026-11-26 21:34:46
310	App\\Models\\Client	32	mobile-app	70cbef97a6a7fd0b58aea6c23445ce13ab1a2474d184a5129853b5fc72c7a360	["*"]	2026-11-26 21:15:21	\N	2026-11-26 21:10:13	2026-11-26 21:15:21
321	App\\Models\\Client	31	mobile-app	9eb94d99d69a95a91953421724cad20e303515e7872f0e4dd9e4cf1507e5d059	["*"]	2026-11-26 22:40:45	\N	2026-11-26 22:39:56	2026-11-26 22:40:45
319	App\\Models\\Client	31	mobile-app	973a1b100e99fbace31426eee41e7a3b9c9dae8d6e3a4f0f301aa4ee297cd743	["*"]	2026-11-26 21:54:40	\N	2026-11-26 21:54:27	2026-11-26 21:54:40
311	App\\Models\\Restaurant	28	merchant-app	ba7bd5e808aa3466d76cbbb6c81cf02172cedd12c083f110381f5ba01366af9b	["*"]	2026-11-26 21:17:45	\N	2026-11-26 21:16:29	2026-11-26 21:17:45
309	App\\Models\\Restaurant	29	merchant-app	fad90e185ea621a67a7b5ae65c51dfbdf5dd24c36b0024a22c4ea5c704be8293	["*"]	2026-11-26 21:15:50	\N	2026-11-26 21:09:14	2026-11-26 21:15:50
318	App\\Models\\Client	31	mobile-app	1b869ec5b46ad3239050efa2276ad4596a15c82719c23e5c269f9e73bd3f5c97	["*"]	2026-11-26 21:50:39	\N	2026-11-26 21:50:31	2026-11-26 21:50:39
326	App\\Models\\Restaurant	46	merchant-app	ee4ff242ffcffaea3c6b4be1a9448df3016514a1be8fd0c740bd184d87bf70ae	["*"]	2026-11-26 23:12:09	\N	2026-11-26 22:54:10	2026-11-26 23:12:09
316	App\\Models\\Restaurant	29	merchant-app	7a7d6d3ab28af4a57824e83bba2052aa8f8d9b60a99f2e1204e15ba639ae6d75	["*"]	2026-11-26 21:54:07	\N	2026-11-26 21:43:49	2026-11-26 21:54:07
322	App\\Models\\Client	31	mobile-app	f904676b8934dc7a1cdf5e08690059724640493ad265db5738d75366d175e73e	["*"]	2026-11-26 22:44:36	\N	2026-11-26 22:44:28	2026-11-26 22:44:36
328	App\\Models\\Restaurant	29	merchant-app	dd6733da745418afec663b70a16a927a1473bff72636ded00f809caf58111e5a	["*"]	2026-11-26 23:29:28	\N	2026-11-26 23:08:08	2026-11-26 23:29:28
324	App\\Models\\Client	31	mobile-app	4f483375aa66d471097ab66861ea3156109e6a8d7597afe8e604c0a582d6a8e4	["*"]	2026-11-26 22:50:12	\N	2026-11-26 22:48:22	2026-11-26 22:50:12
323	App\\Models\\Client	31	mobile-app	ec9c1a0d1ebc57bf26ac576bdc8ba7e2f3b7eb4798685b5da69b3dad038cb219	["*"]	2026-11-26 22:46:32	\N	2026-11-26 22:46:28	2026-11-26 22:46:32
320	App\\Models\\Restaurant	29	merchant-app	4781b663c044dde74a2e8b53ac66f3caf6afbd45c8714ba46f922f7e8d70eec8	["*"]	2026-11-26 22:49:58	\N	2026-11-26 22:38:31	2026-11-26 22:49:58
327	App\\Models\\Client	32	mobile-app	f0449053cb29fd21e8a032ea53ad693c106b750a418046d84852528ff8552821	["*"]	2026-11-26 23:04:42	\N	2026-11-26 22:58:44	2026-11-26 23:04:42
325	App\\Models\\Client	32	mobile-app	dc2c84fe42b726a03b44a8c3ed1bea85abd9a0824bbb64b916a33ec926375a36	["*"]	2026-11-26 22:58:14	\N	2026-11-26 22:52:11	2026-11-26 22:58:14
330	App\\Models\\Client	1	mobile-app	053adb209c2f9058a0efb6a9f31e554fb219cc2014ce6a831028774873cd53fb	["*"]	2026-11-26 23:19:48	\N	2026-11-26 23:19:38	2026-11-26 23:19:48
329	App\\Models\\Client	32	mobile-app	ddcc7b706edb7364a7f3bf5f6ae5a2160ef973afb608eeaaa3e54168e2e25412	["*"]	2026-11-26 23:41:45	\N	2026-11-26 23:08:24	2026-11-26 23:41:45
303	App\\Models\\Restaurant	28	merchant-app	c9e0502d1a13f7dbc37b9764b1c22d53ebbdedd9560d7daac1f91b23ae37894f	["*"]	2026-11-27 08:44:15	\N	2026-11-26 20:42:28	2026-11-27 08:44:15
338	App\\Models\\Client	1	mobile-app	dbd5b58032e547d868efd7a5f49c91af13a5f364adb7da6c46ea1b18107a61e4	["*"]	2026-11-26 23:54:20	\N	2026-11-26 23:54:16	2026-11-26 23:54:20
331	App\\Models\\Client	1	mobile-app	0ac5d746ee5da74c79eb1b7e49d5e59c7f0a5774f6570f7d21cb5f9d2da3f1cd	["*"]	2026-11-26 23:24:21	\N	2026-11-26 23:24:11	2026-11-26 23:24:21
355	App\\Models\\Restaurant	50	merchant-app	736733cbd9f7c93fb98ce22c482eaa51e93f2c5a5d03580c88b6ef75bb86daec	["*"]	2026-11-28 18:16:32	\N	2026-11-28 00:40:29	2026-11-28 18:16:32
333	App\\Models\\Client	31	mobile-app	00863af3e5a9739cdb2d7a7656136d82881e79b2f800a057d491786dd2cd6004	["*"]	2026-11-26 23:28:26	\N	2026-11-26 23:27:18	2026-11-26 23:28:26
340	App\\Models\\Client	32	mobile-app	3e8a0362e3fbce0b48257278de72d217ffb29a5e59144eaff3b9150c8ef2907a	["*"]	2026-11-27 10:22:19	\N	2026-11-27 07:49:24	2026-11-27 10:22:19
342	App\\Models\\Restaurant	29	merchant-app	4d5042037cae2e81f2d5e35c13dac6d4057a163ea92ba0de98511666b32f9ad3	["*"]	2026-11-27 10:25:47	\N	2026-11-27 09:50:20	2026-11-27 10:25:47
346	App\\Models\\Client	33	mobile-app	151189363f90de7f865c7acdca4457a8e75525a1882d87000394d2582df36a9c	["*"]	2026-11-27 12:20:58	\N	2026-11-27 12:19:05	2026-11-27 12:20:58
360	App\\Models\\Client	1	mobile-app	7e89dfa63653b775a125511e95694891dd797cb78cf1eb49c2e2033cc5b90b1a	["*"]	2026-11-28 12:19:46	\N	2026-11-28 11:41:19	2026-11-28 12:19:46
345	App\\Models\\Client	6	mobile-app	bb7753a4b3ee3aadff6360e0c20ca3b89aeeb4c9cbbae94383eb8d5702a4ac71	["*"]	2026-11-27 12:35:16	\N	2026-11-27 12:13:23	2026-11-27 12:35:16
344	App\\Models\\Client	7	mobile-app	56e99bf2e6947a2eb848ccd55de0c8feac68e47aff0672defa8f173f36a3f5d0	["*"]	2026-11-27 12:21:49	\N	2026-11-27 11:20:23	2026-11-27 12:21:49
332	App\\Models\\Restaurant	47	merchant-app	d2569c7ac8952c89f7505670c9b5084fb4793ba005203e949e8f33af74d3b48d	["*"]	2026-11-26 23:36:53	\N	2026-11-26 23:25:50	2026-11-26 23:36:53
347	App\\Models\\Client	7	mobile-app	f96c35e65ba7598b35239a6ada0819c925b37dc2e856c8eef3d812818c12a816	["*"]	2026-11-27 12:25:59	\N	2026-11-27 12:23:09	2026-11-27 12:25:59
337	App\\Models\\Client	1	mobile-app	de20c93a7961873ee492decb1bebc6affbad3d1e58f9607dc746b100da2be650	["*"]	2026-11-26 23:42:15	\N	2026-11-26 23:42:11	2026-11-26 23:42:15
356	App\\Models\\Client	35	mobile-app	f892922d0e2e30d9e1e4dc2a66b698aa23a3056c140ad48e42faf9feed271bd7	["*"]	2026-11-28 01:00:56	\N	2026-11-28 00:52:08	2026-11-28 01:00:56
362	App\\Models\\Restaurant	28	merchant-app	49c1b6f311040ad209297d74b307322a631e5c595f5879268d72ce3d7de56e1b	["*"]	2026-11-28 12:38:42	\N	2026-11-28 12:18:13	2026-11-28 12:38:42
349	App\\Models\\Restaurant	29	merchant-app	42598ed8b79c9d79e95ec791c10456ab6f4e21b710093044db25b29b67d0ab2f	["*"]	2026-11-27 22:57:35	\N	2026-11-27 22:41:36	2026-11-27 22:57:35
343	App\\Models\\Client	6	mobile-app	0aa185c3b8b365e8038f4165dc9cb5723c0f7132a686ff924410629557f55491	["*"]	2026-11-27 12:12:10	\N	2026-11-27 10:08:08	2026-11-27 12:12:10
336	App\\Models\\Restaurant	48	merchant-app	3b667864e9c755b7a9e561d031971357c9d73ba127d6276f661e981c9913d924	["*"]	2026-11-27 23:52:42	\N	2026-11-26 23:35:26	2026-11-27 23:52:42
348	App\\Models\\Restaurant	28	merchant-app	5e3c49e5df794ed93276f5ab6abd7001c8630622074a61e5ea8ee38323572647	["*"]	2026-11-27 22:36:54	\N	2026-11-27 22:09:42	2026-11-27 22:36:54
361	App\\Models\\Restaurant	28	merchant-app	46d05b9785c6b4d0817c9c25a7aeab51b124313b68f6e43b72de9a133f30e8ae	["*"]	2026-11-28 16:40:29	\N	2026-11-28 11:58:56	2026-11-28 16:40:29
354	App\\Models\\Client	35	mobile-app	f83ec04ce2d3086c8a57e12855608d5def362a84aa474653792690df44b2e583	["*"]	2026-11-28 18:10:56	\N	2026-11-28 00:04:02	2026-11-28 18:10:56
359	App\\Models\\Restaurant	51	merchant-app	337e25d2d223202a4b4549669cd7269bc1c8cdf17891217283fb891060350d51	["*"]	2026-11-28 12:16:41	\N	2026-11-28 10:27:47	2026-11-28 12:16:41
\.


--
-- Data for Name: plans; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.plans (id, name, slug, price_monthly, price_yearly, max_staff, max_loyalty_programs, max_clients, allows_cashback, allows_vip, allows_auto_notifications, allows_geolocation, allows_marketplace, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: referrals; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.referrals (id, restaurant_id, referrer_client_id, referrer_card_id, referred_client_id, referred_card_id, status, validated_at, reward_loyalty_reward_id, created_at, updated_at, referred_reward_loyalty_reward_id) FROM stdin;
1	2	1	2	2	3	pending	\N	\N	2026-08-29 16:03:30	2026-08-29 16:03:30	\N
2	1	1	1	2	4	validated	2026-08-29 16:06:41	1	2026-08-29 16:04:44	2026-08-29 16:06:41	\N
3	17	4	15	1	16	validated	2026-09-03 15:47:25	12	2026-09-03 15:44:54	2026-09-03 15:47:25	\N
4	17	4	15	8	17	pending	\N	\N	2026-09-03 16:04:49	2026-09-03 16:04:55	13
5	17	4	15	9	18	pending	\N	\N	2026-09-03 16:07:21	2026-09-03 16:07:27	15
6	17	4	15	10	19	pending	\N	\N	2026-09-03 16:13:21	2026-09-03 16:13:27	17
7	17	4	15	11	20	pending	\N	\N	2026-09-03 16:15:08	2026-09-03 16:15:14	19
8	28	18	23	27	32	validated	2026-10-07 07:24:51	\N	2026-10-23 07:24:51	2026-10-23 07:24:51	\N
\.


--
-- Data for Name: restaurant_affinities; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.restaurant_affinities (id, restaurant_id, related_restaurant_id, score, computed_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: restaurants; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.restaurants (id, uuid, name, email, phone, password, plan_id, logo_url, address, city, location, qr_token, status, created_at, updated_at, category, description, whatsapp, instagram, facebook, tiktok, oauth_provider, oauth_id, sms_credits, country, short_code, notification_preferences, opening_hours, deleted_at, proximity_settings, social_profiles, fcm_suspended, fcm_suspended_at, fcm_suspension_reason) FROM stdin;
9	9bdd4530-3a99-4d45-90e0-83a5d07af835	moi	tre@gmail.com	+228 97148255	$2y$12$a1vlIjvY17nxjNQytN6fSuX1kT.FelJdesAGl13VUqNi63JBA8Crq	\N	\N	\N	ouity	0101000000E3C798BB9690F33F9E5E29CB10871840	62105afc-ba59-4128-8af1-801e252efec4	active	2026-08-31 20:23:55	2026-09-29 00:34:54	Hôtel	\N	\N	\N	\N	\N	\N	\N	100	Togo	CDUCZ76Y	\N	\N	\N	\N	\N	f	\N	\N
10	cf14bcf6-fe91-4ef3-b0a3-6ae8a7a908bd	ZERTH	tyuin@gmail.com	+228 96322523	$2y$12$mYljgvBtPVXKJ43zPymQVuuESXVErqPtOY4mvskxuhpIcvrm7YiFK	\N	\N	\N	redd	0101000000E3C798BB9690F33F9E5E29CB10871840	e037ffcf-015a-43a6-b7eb-06d4c7aad9e6	active	2026-08-31 22:45:44	2026-08-31 22:49:44	Pharmacie	\N	\N	\N	\N	\N	\N	\N	100	Togo	YJKHXNLS	\N	\N	\N	\N	\N	f	\N	\N
3	484176f2-24ea-4946-8a0b-a3ac82b8a7dd	X	t1@example.com	\N	$2y$12$Qxov4mG9KC4nu68FAzmpoenrCKzou45P9WXxWxoj5M8CwaQFP0vlC	\N	\N	\N	\N	\N	df7819e8-9cc2-4c29-b160-77141622ad06	active	2026-08-29 17:03:51	2026-09-29 00:35:08	Restaurant	\N	\N	\N	\N	\N	\N	\N	100	\N	JYSCIL5N	\N	\N	\N	\N	\N	f	\N	\N
5	9eb73cd3-6482-4375-9367-872bf65fc07f	Medard	mmedard@gmaul.com	+228 97148222	$2y$12$3WyETAhqy3VBewt3biia0eo7GProROByCJtblO8hG6d13Zl7ynmPO	\N	\N	\N	leme	0101000000E3C798BB9690F33F9E5E29CB10871840	a94c167f-795b-4912-be26-3fd365e895b2	active	2026-08-31 18:25:12	2026-08-31 18:26:26	Pâtisserie	\N	\N	\N	\N	\N	\N	\N	100	Togo	L50BTBFE	\N	\N	\N	\N	\N	f	\N	\N
6	b66c34ce-616a-4265-97dd-a2e93fa81257	TRUSTY	medy@gmail.com	+228 20059695	$2y$12$Vf.OyxrO1MRPALR8lSrsP.X9ej6XLTuo9FntJHju8VVYZJvIwqp0C	\N	\N	\N	Baguida	0101000000E3C798BB9690F33F9E5E29CB10871840	c5d7e050-1e70-4094-ac9b-c43618a36917	active	2026-08-31 19:44:32	2026-08-31 19:45:32	Salon de beauté	\N	\N	\N	\N	\N	\N	\N	100	American Samoa	ACRVXARN	\N	\N	\N	\N	\N	f	\N	\N
20	8197e3e3-8937-4696-9d6f-aa9805373f89	ooooo	otidumeando+5@gmail.com	+228 97646464	$2y$12$BgDhoNSD3JmAPSgDgTQFA.w5AN9u9pMsUBR7hTZAY/m5y8i3N31am	\N	\N	aaa	lome	0101000000E3C798BB9690F33F9E5E29CB10871840	03a90149-7000-4ff1-a2b3-7e2c92077edc	active	2026-09-03 21:25:40	2026-10-06 19:01:26	Hôtel	\N	\N	\N	\N	\N	\N	\N	100	Togo	KHS3JATY	\N	\N	\N	\N	\N	f	\N	\N
7	34002d49-9a6e-4084-983e-6111a90db832	MOIU	magy@gmail.com	+228 97152513	$2y$12$QDp2ebF0PMPwFJ2tMzK7gOl8vs600TVgErnSc/KU/BwOkXOrL16wm	\N	\N	\N	bahk	0101000000E3C798BB9690F33F9E5E29CB10871840	67800af4-3963-4ffb-b2e4-fb71231e8379	active	2026-08-31 19:49:46	2026-08-31 19:50:13	Restaurant	\N	\N	\N	\N	\N	\N	\N	100	Togo	PYUMLLQU	\N	\N	\N	\N	\N	f	\N	\N
8	1bc672db-38ce-4846-a763-59c26a4f8bd1	AZSTY	ins@gmail.com	+228 98555254	$2y$12$qqcZhjUjdo94VagpoowdGOAiG.L6zuoghua7xZuGQlmzDmiIVdH0i	\N	\N	\N	eeercd	0101000000E3C798BB9690F33F9E5E29CB10871840	00c7e01b-2534-422f-b48e-518409d17ac5	active	2026-08-31 20:11:22	2026-08-31 20:12:31	Salon de beauté	\N	\N	\N	\N	\N	\N	\N	100	Togo	5ZLJ8ZAU	\N	\N	\N	\N	\N	f	\N	\N
17	339ce206-a354-494a-92bf-8655f8e91d3c	maelys	kokou8010@gmail.com	+228 98472733	\N	\N	\N	Anfamé	Lomé	0101000000EFA18ED8386CF43FABCE6A813DAE1840	69eafc97-c3a3-43e7-be07-cd64a826cc14	active	2026-09-03 15:37:23	2026-09-03 15:38:06	Pharmacie	\N	\N	\N	\N	\N	google	xupIZWv3FAUBjwT0siR2omPNJ2E3	100	Togo	H89DS2EQ	\N	\N	\N	\N	\N	f	\N	\N
19	158b0c0b-2610-4c7e-a569-fcb124d0c8f1	aaaa	otidumeando+4@gmail.com	+228 98472706	$2y$12$iQ.BAPT2.AlOme4a//xzhehXCsHjvzbAn7P1lWRRThxeyOC.qQO1q	\N	\N	Anfamé	Lomé	01010000008617E9EA336CF43F81F398373DAE1840	7dafe45d-21c0-4206-ad7f-35c703aa8e0a	active	2026-09-03 20:49:26	2026-10-06 19:01:27	Pâtisserie	\N	\N	\N	\N	\N	\N	\N	100	Togo	XM1IDLMW	\N	\N	\N	\N	\N	f	\N	\N
21	60a2d9d6-e19e-4434-a58f-17599ca5d16d	aaa	otidumeando+6@gmail.com	+228 98472999	$2y$12$k0iMGgpHK8/y9de4nMnRG.w7G4cfSs9ZvYZ/Hah6UkktznuCqqZIG	\N	\N	Anfamé	Lomé	010100000043780F2B376CF43F5818C7ED3CAE1840	cde380b1-bcfc-42cd-ba0f-dfda5ef6a074	active	2026-09-03 21:32:01	2026-10-06 19:01:28	Restaurant	\N	\N	\N	\N	\N	\N	\N	100	Togo	M9XVHPDY	\N	\N	\N	\N	\N	f	\N	\N
13	125035b3-425b-4532-bf6b-38ef5074e897	Ets AKIF 🫠	webvision228@gmail.com	+228 98472713	\N	\N	\N	Anfamé	Lomé	010100000056EF703B346CF43FB7D8486D3DAE1840	c98eaf8e-ac1e-418f-b008-7f6ae4ec78c2	active	2026-09-01 16:32:59	2026-09-01 16:33:54	Restaurant	\N	\N	\N	\N	\N	google	ej5JNnFwfgS2YG4OrwgafgkbznB2	100	Togo	5KU3NMXU	\N	\N	\N	\N	\N	f	\N	\N
18	6c41331c-3e54-4a56-951d-1853adb3bb20	nij	medkoudigue@gmail.com	+228 90909999	$2y$12$5CBkH2MZLoX8nEPvo6uXyekwQoiH8oar9Bc7i5/WzktCj9oSfs9my	\N	\N	\N	POUI	0101000000E82BFA3DBE78F53FB25F1B30A3BA1840	5e048676-f4dc-4f89-9761-8da426452b3f	active	2026-09-03 18:55:44	2026-09-03 18:56:32	Salon de beauté	\N	\N	\N	\N	\N	\N	\N	100	Albania	GHPNSFFD	\N	\N	\N	\N	\N	f	\N	\N
16	7fa6974b-f3e6-4129-a187-11e50b1ea44a	MASH DY	meda@gmail.com	+228 98985253	$2y$12$Cxd6Ug.axWqu.VowxOGHZe68DHYPO23IHu1YvOqHh1IAc9FN0Kn1.	\N	storage/logos/7fa6974b-f3e6-4129-a187-11e50b1ea44a.jpg?v=1788361755	\N	34quart	0101000000E3C798BB9690F33F9E5E29CB10871840	f0894461-fc5f-4d0a-877c-b3481ddad336	active	2026-09-02 15:07:23	2026-09-28 16:56:18	Salon de coiffure	\N	\N	\N	\N	\N	\N	\N	100	Togo	OYOYLKCR	\N	\N	\N	\N	\N	f	\N	\N
22	329c5014-9160-4ee7-bc5a-538e5d1a1c51	REDT	med@gmail.com	+228 96932533	$2y$12$1TE5VTP3ErX8FW1yZcgozeBo7cEKsPl2V/MRHau4DkMqWQlf99Ds6	\N	\N	sapientia	avepozo	0101000000E3C798BB9690F33F9E5E29CB10871840	3fc3b977-14be-4fa0-ba77-116be5b866ee	active	2026-09-05 14:34:37	2026-09-05 14:36:15	Pâtisserie	\N	\N	\N	\N	\N	\N	\N	100	Togo	JSO8FGAY	\N	\N	\N	\N	\N	f	\N	\N
23	1d11b32c-f574-4e6d-8957-f109ffc7571b	aaaaa	medard@gmail.com	+228 98472233	$2y$12$9cQcuI993ZZQdQuq/CdPGO/kgoUBCPyaTVW/8Lja2vtJ/Xpr6yRI.	\N	\N	Anfamé	Lomé	0101000000BE3C539E2F6CF43F351A0AE93AAE1840	abe646ac-a506-42b6-b7f0-61286fc6f824	active	2026-09-05 21:36:51	2026-09-05 21:44:20	Supérette	\N	\N	\N	\N	\N	\N	\N	100	Togo	RJY27KPY	\N	\N	\N	\N	\N	f	\N	\N
14	186bcb3a-84db-4c5c-a3de-d382f4809875	LPV	digitalvisiontg@gmail.com	+228 98472714	\N	\N	storage/logos/186bcb3a-84db-4c5c-a3de-d382f4809875.jpg?v=1788280961	Anfamé	Lomé	0101000000CF73FA30316CF43FABCE6A813DAE1840	d02827d7-8c16-4789-8dd5-69cabfa4706a	active	2026-09-01 16:40:44	2026-09-28 16:56:18	Parfumerie	\N	\N	\N	\N	\N	google	izeuWSA77RX6xq2eMIZOOugEdHE3	99	Togo	LRYCELBS	\N	\N	\N	\N	\N	f	\N	\N
29	97161ed7-086e-43a2-badc-4850b7c94c18	aaqqmmm	otidumeando+8@gmail.com	+228 65500000	$2y$12$msmXbmCRAi2/2JG4Gvd1iOG3dyRz4qbk86ap.w17tGQXLMaWxn2O6	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/logos/97161ed7-086e-43a2-badc-4850b7c94c18.jpg?v=1795722641	Anfamé	Lomé	0101000000A8853710376CF43FDA6674513EAE1840	bfa03f08-b45a-446b-b5ce-62ab0d94ac77	active	2026-09-28 00:36:01	2026-11-26 19:50:41	Salon de beauté	\N	\N	\N	\N	\N	\N	\N	100	Togo	VTH9ASVT	\N	\N	\N	\N	\N	f	\N	\N
25	ba54ef86-c391-42c7-8967-dba100405de0	Copa	hotel@gmail.com	+228 98421846	$2y$12$VhJfP2GiG8TEcRjedaEPhOnl484tf9eBEFOMlId13LKaFqfkTrjYG	\N	\N	Anfamé	Lomé	0101000000BEFAD3A12E6DF43F3263C0481EAE1840	a9be04c0-f990-4964-8944-1de20d17794f	active	2026-09-05 22:04:42	2026-09-05 22:05:33	Hôtel	\N	\N	\N	\N	\N	\N	\N	100	Togo	3GHLJU21	\N	\N	\N	\N	\N	f	\N	\N
30	5f79b06e-9e36-43bc-a572-23d6fd9b9e64	\N	otidumeando+9@gmail.com	\N	$2y$12$skyjjHHni31Q0yq3Ctb2V.Z5V/XoZHGppC5qFia3QYCGEjMnm4uP6	\N	\N	\N	\N	\N	658f08df-d6fa-41a0-8922-c1487012faa9	active	2026-09-28 02:25:01	2026-10-06 19:01:32	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	5IVJME1H	\N	\N	\N	\N	\N	f	\N	\N
27	d523b3ac-3c27-4c31-bd0b-fa2567db4131	wuzShop	wus@gmail.com	+228 97825125	$2y$12$r72RCNJJ61H/4yC9B4RIvO/4GXqUTTR6x8CFamaxkQCmn4p8oVoae	\N	\N	yougi	tyu	0101000000E3C798BB9690F33F9E5E29CB10871840	926ca864-58a6-4587-85b6-2716d8dd0651	active	2026-09-08 20:33:04	2026-09-08 20:33:55	Friperie	\N	\N	\N	\N	\N	\N	\N	100	American Samoa	83JWORWB	\N	\N	\N	\N	\N	f	\N	\N
2	304a1ba0-5a75-4894-a111-22dca4ecbb5f	La Belle	kengboothnelioraphaelo@gmail.com	+228 98472702	$2y$12$1r1VG2mnGn5Y4c2vzSx7l.xstdzRyxJ9W/ljDM5VABD6BQ1S9C4hG	\N	storage/logos/304a1ba0-5a75-4894-a111-22dca4ecbb5f.jpg?v=1788279795	Anfamé	Lomé	0101000000805AB164336CF43F525B8F673CAE1840	e0c77adc-2c8b-4014-874c-780ecbdfbd28	active	2026-08-29 15:59:38	2026-10-06 19:01:33	Pâtisserie	\N	\N	\N	\N	\N	google	sB9QLVwBTEQEYk68itae0n5CBCk1	100	Togo	TH7M43N7	\N	\N	\N	\N	\N	f	\N	\N
4	b0cdbd98-ed4a-42e7-90d6-d80b207611a7	MedSHOP	medard1@gmail.com	+228 97148251	$2y$12$LWMz2qFHVO3hovLGr3YZOO/G9jbWiJMv5K0soPxKV4qFaanHHOU2.	\N	storage/logos/b0cdbd98-ed4a-42e7-90d6-d80b207611a7.jpg?v=1788194002	Avenue de Sarakawa, Quartier Administratif	Lomé	0101000000C218D53D1A72F33F6478C2AF627E1840	db839c12-b153-4bff-8cd1-5d75d106d2c5	active	2026-08-31 16:26:06	2026-09-28 16:56:18	Friperie	\N	\N	\N	\N	\N	\N	\N	100	Togo	1LLWKPOA	{"new_client":true,"reward":true,"low_sms":true,"weekly_report":false,"promotions":false}	\N	\N	\N	\N	f	\N	\N
11	ae250930-d810-4677-860f-23cf82eefb16	Bio Hôtel	klinhome228@gmail.com	+228 98472711	\N	\N	storage/logos/ae250930-d810-4677-860f-23cf82eefb16.jpg?v=1788280085	Anfamé	Lomé	0101000000089C5BD71E6CF43FD00CE2033BAE1840	08fb161b-f170-4975-a6df-3985487ea9fd	active	2026-09-01 16:24:03	2026-09-28 16:56:18	Hôtel	\N	\N	\N	\N	\N	google	WnoVX7H8BARerInKwm5ppjySTGl2	100	Togo	BKUUMBRS	\N	\N	\N	\N	\N	f	\N	\N
15	03d69db1-ddb7-4124-8234-731329d6d901	LOTUS spa 🧘‍♀️	raphraph0808@gmail.com	+228 98472715	\N	\N	storage/logos/03d69db1-ddb7-4124-8234-731329d6d901.jpg?v=1788281363	Anfamé	Lomé	0101000000316B18F4946BF43F90EA854C43AE1840	d8e2c15d-8b41-495c-b57d-694ce1025193	active	2026-09-01 16:46:24	2026-09-28 16:56:18	Spa	\N	\N	\N	\N	\N	google	atE0Kk9W6xSayppgK6bfR66JY9D3	100	Togo	F8AS7BVA	\N	\N	\N	\N	\N	f	\N	\N
12	9c6695c1-ca85-4b7d-a3a8-e4883241111a	7Sp🌶ce	bellaekoue3@gmail.com	+228 98472712	\N	\N	storage/logos/9c6695c1-ca85-4b7d-a3a8-e4883241111a.jpg?v=1788280251	Anfamé	Lomé	0101000000949746DD186CF43F05F291393BAE1840	d8e919c3-062c-4f09-ae09-7e92bb7b1691	active	2026-09-01 16:29:40	2026-09-28 16:56:18	Restaurant	\N	\N	\N	\N	\N	google	7I2trBkL3lTHNNob3y1hQBVcuwA2	100	Togo	QVPR95RK	\N	\N	\N	\N	\N	f	\N	\N
31	fbd3896b-2757-46ee-beca-7ddae42c1a0c	Chez Luigi	luigi2@example.com	\N	$2y$12$WvCIpExoce.6p2vuT4S.buIinUowcBqk0Ku5kc2t1RP2CQIb14umi	\N	\N	\N	\N	\N	3a0936fc-44d9-48c6-b38f-80ab538fb6ce	active	2026-09-29 01:39:08	2026-09-29 01:39:08	Restaurant	\N	\N	\N	\N	\N	\N	\N	100	\N	4CJ8NBTD	\N	\N	\N	\N	\N	f	\N	\N
37	69db9f4e-c3ef-45db-9eea-a8101740df04	wwwww	okk274210@gmail.com	+228 98478800	\N	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/logos/69db9f4e-c3ef-45db-9eea-a8101740df04.jpg?v=1790869267	Lomé - Aného National Road	Togo komé	0101000000ADF6555E97A6F53F9E3EA7C585B01840	123bbd91-c9b6-41af-99bc-4e4bd40e49d8	active	2026-10-01 15:37:25	2026-10-01 15:41:07	Pâtisserie	\N	\N	\N	\N	\N	google	posdUzsjDNZSit4pDTgJI03pRe13	100	Togo	HVJNTI7O	\N	\N	\N	\N	\N	f	\N	\N
36	8aa6b034-1f34-4e8e-a29d-8ca6a88b4ff6	\N	kenoti081205@gmail.com	\N	\N	\N	\N	\N	\N	\N	8f71c7e2-9895-44d8-91ab-1468cddc86fd	active	2026-10-01 15:04:39	2026-10-01 15:04:39	\N	\N	\N	\N	\N	\N	google	b1Tku3rg8kZ2BD0TDCYDfUuldtQ2	100	\N	PHFSPV9I	\N	\N	\N	\N	\N	f	\N	\N
38	f8527d21-e5ac-45f5-8cea-cd78b6bd1785	aaaağ	kgm5starz@gmail.com	+228 98477443	\N	\N	\N	Cacaveli	Région Maritime	01010000000D1CD0D215ECF23FBD361B2B31CF1840	dcf4b6a2-4a83-45c5-9e83-af627f036587	active	2026-10-01 17:38:07	2026-10-01 18:07:34	Salon de beauté	\N	\N	\N	\N	\N	google	07Mks5BpfNh7JlcXU265NB8UQYq1	98	Togo	QLJJOBLG	\N	\N	\N	{"enabled":true,"radius_m":500,"title":"Vous \\u00eates tout pr\\u00e8s de nous !","message":"Passez nous voir et profitez de vos avantages fid\\u00e9lit\\u00e9.","cooldown_hours":24}	\N	f	\N	\N
24	dc8b2f43-88f0-4063-bd19-9ff0a618632a	bbbb	othnelio@gmail.com	+228 98472235	$2y$12$n4K6y5f5NlfhEs.uovxyRe.QqK/1gZY.gJjlgEswqixpV4WYclLji	\N	\N	Anfamé	Lomé	01010000002907B309306CF43FDC16C0EF3AAE1840	6d97dcc5-ada5-4d70-970a-d13487bedf17	active	2026-09-05 21:43:29	2026-10-06 19:01:29	Supérette	\N	\N	\N	\N	\N	\N	\N	100	Togo	OZXPPW1Y	\N	\N	\N	\N	\N	f	\N	\N
41	ab083c66-f861-4445-97dc-4df5778c15b8	\N	otidumeando+15@gmail.com	\N	$2y$12$o0PkU5bF29FLLgzVCioQ/.QFPWdOwlNe5x7yI8lxcvVZNPs842rzy	\N	\N	\N	\N	\N	1d9aa73f-1d5d-4814-b795-c1f941aef11a	active	2026-11-26 10:02:42	2026-11-26 10:02:42	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	P148DN14	\N	\N	\N	\N	\N	f	\N	\N
26	16220825-f8ab-4c65-b8a9-e3c71ade024e	aaaagg	otidumeando+6@gmail.como	+228 98423588	$2y$12$nh9jHj5lhlKFK7XwuLrmvu7PGXMOgTu/PfEXo.ZYNofppolsNnUYq	\N	\N	tokoin	Lomé	0101000000E3C798BB9690F33F9E5E29CB10871840	f7cd94fe-3b09-44fa-a58e-3d4d88063a5d	active	2026-09-08 09:43:56	2026-10-06 19:01:31	Salon de beauté	\N	\N	\N	\N	\N	\N	\N	100	Togo	83ZBS9HU	\N	\N	\N	\N	\N	f	\N	\N
32	089c9065-feb5-4b9c-a0b4-02464246ae37	\N	otidumeando+10@gmail.com	\N	$2y$12$y6I6i4LFLNJgDDnM9.4ts.jl3CdCBAEOHBuTJD40ainQnR/cVUiMO	\N	\N	\N	\N	\N	9d4e80d7-6677-4274-a477-442bf2c551a6	active	2026-10-01 15:00:21	2026-10-06 19:01:34	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	KGBHGXLE	\N	\N	\N	\N	\N	f	\N	\N
33	a97b586f-16e3-46f2-8d06-6eecdc381dd3	\N	otidumeando+11@gmail.com	\N	$2y$12$TfjzGoXjMWbLXio0l9SEKuU5awplqwmMkar7D/TgHB5ati3F.wMtu	\N	\N	\N	\N	\N	a6ddded7-088a-49fc-9f1b-8c498e9eb71d	active	2026-10-01 15:00:29	2026-10-06 19:01:34	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	HMFIAIHM	\N	\N	\N	\N	\N	f	\N	\N
34	4fa9abd7-71ea-43fc-8833-cf00dee52d4a	\N	otidumeando+12@gmail.com	\N	$2y$12$z0TcGb65HfFxThdtyEypUe3x2ZqU0uu90K3FYjuQcwIbfQYn2B7PG	\N	\N	\N	\N	\N	9c5aa3fa-10ae-4855-af7f-1e26a692d4a6	active	2026-10-01 15:03:14	2026-10-06 19:01:35	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	JTPCM0ZO	\N	\N	\N	\N	\N	f	\N	\N
35	7030ddf5-93df-4a6e-9d17-08d37ac1aaaa	\N	otidumeando+13@gmail.com	\N	$2y$12$unE2Y.SCUggRrHLY0vu54O3ZiOYz6BuIlIXHrYWtz/T6qPXHlRxSS	\N	\N	\N	\N	\N	dfb2d739-4d01-4691-94c9-3a4ebed5bd47	active	2026-10-01 15:03:22	2026-10-06 19:01:36	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	SGBODB6F	\N	\N	\N	\N	\N	f	\N	\N
39	09b02345-4c07-4284-91a4-0d8ffb0725e0	\N	otidumeand@gmail.com	\N	$2y$12$BvLdPEnmAoAdQ/UmxG0LpO16tgrab1CYqchHwTNhEIXSJwasWjKF2	\N	\N	\N	\N	\N	ef2c4b11-4b7b-400c-a85f-979962f36fd1	active	2026-10-06 15:46:04	2026-10-06 19:01:37	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	V0GJI5NU	\N	\N	\N	\N	\N	f	\N	\N
40	3c48043b-f684-4999-9383-88d334e13593	\N	lome@gmaim.com	\N	$2y$12$bplSpuiVITreis6J33XkFeAe4.zuz6/DsDbnz0lwVYivcmc.SyO2q	\N	\N	\N	\N	\N	695bec8e-9db3-42a3-8b17-c483ecd99dcb	active	2026-10-07 18:01:19	2026-10-07 18:01:19	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	MHLCNG7G	\N	\N	\N	\N	\N	f	\N	\N
42	5b9cd303-a704-4200-a89f-b2d5fc23deff	\N	otidumeandoaaaa@gmail.com	\N	$2y$12$apk7NvBG7C2FwF3c4JieyOQfkA4i0CS5RhlUb48dd/po.uRrhcObu	\N	\N	\N	\N	\N	7769be12-3c79-43fa-8438-1274aefd3d2b	active	2026-11-26 10:06:07	2026-11-26 10:06:07	\N	\N	\N	\N	\N	\N	\N	\N	100	\N	YCVHHKYN	\N	\N	\N	\N	\N	f	\N	\N
1	9206bf00-e45c-4c2d-a22a-03a45e688a8d	Papiro	otidumeando@gmail.com	+228 98472701	$2y$12$eNlxS2HKwC2dKaNl.TeTy.hRHnMTacFJIBOKoIBOUg1benEtk58nC	\N	\N	Anfamé	Lomé	010100000038FE9F1E366CF43F2B6DCC4642AE1840	9a2d3e63-1fe0-40b5-8b16-c793d22b7827	active	2026-08-29 15:57:46	2026-11-26 11:33:47	Salon de beauté	\N	\N	\N	\N	\N	\N	\N	39	Togo	2XT3GUOA	\N	\N	\N	{"enabled":true,"radius_m":750,"title":"C'est l'heure de votre pause ! \\u2615","message":"Faites une halte chez nous et d\\u00e9bloquez votre prochaine r\\u00e9compense.","cooldown_hours":24}	\N	f	\N	\N
44	9d757ec2-18bf-4325-827f-ce3d7af26d0c	Afriklub	oti081205@gmail.com	+228 98989898	\N	\N	\N	Anfamé	Lomé	0101000000E7A49CD43C6CF43FDF03CF1841AE1840	1b2d5f00-a8b7-4e9b-ab68-af319c05a6bd	active	2026-11-26 12:35:46	2026-11-26 16:44:02	Loisir&Sport	\N	98989898	saint germain	saint germain	saint germain	google	l0vvg5Ww6mW0hyoXz9nzsvRozUm2	91	Togo	NMYOEUS6	\N	\N	\N	\N	\N	f	\N	\N
45	29c067c1-c27b-4d7e-a555-fdb4b8349660	Hélène tresse	helenefadjinou@gmail.com	+228 98422111	\N	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/logos/29c067c1-c27b-4d7e-a555-fdb4b8349660.jpg?v=1795718365	Anfamé	Lomé	0101000000210AC105346CF43F1459106F42AE1840	be1e9cf5-7524-460b-94b8-ba5de836b842	active	2026-11-26 18:35:23	2026-11-26 18:51:17	Salon de coiffure	\N	\N	\N	\N	\N	google	qEcpoSxBPoStyZEafs2Oo8MyBl83	98	Togo	ZWPVLPTI	\N	\N	\N	\N	\N	f	\N	\N
28	0ed43240-d7ad-4198-9f8a-28623490e4b2	Bamboo	otidumeando+7@gmail.com	+228 98472703	$2y$12$edoBZo.HBeyaZzYbzRaMG.83I7fEu/n/xzYLEwZltkMLgbq5EwCDK	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/logos/0ed43240-d7ad-4198-9f8a-28623490e4b2.jpg?v=1795721402	Anfamé	Lomé	0101000000DF6DDE38296CF43F351A0AE93AAE1840	d3ee55ab-828d-4362-91ff-93744b7822ad	active	2026-09-23 22:22:41	2026-11-26 19:33:21	Boutique	\N	22898472701	developpeur_code	profile.php?id=100087507951139	otineliokgb	\N	\N	2	Togo	FCKQ5BBL	\N	\N	\N	{"enabled":true,"radius_m":500,"title":"Vous \\u00eates tout pr\\u00e8s de nous !","message":"Passez nous voir et profitez de vos avantages fid\\u00e9lit\\u00e9.","cooldown_hours":24}	{"whatsapp":{"name":"22898472701","link":"https:\\/\\/wa.me\\/22898472701","url":"https:\\/\\/wa.me\\/22898472701"},"instagram":{"name":"developpeur_code","link":"https:\\/\\/instagram.com\\/developpeur_code","url":"https:\\/\\/instagram.com\\/developpeur_code"},"facebook":{"name":"profile.php?id=100087507951139","link":"https:\\/\\/facebook.com\\/profile.php?id=100087507951139","url":"https:\\/\\/facebook.com\\/profile.php?id=100087507951139"},"tiktok":{"name":"otineliokgb","link":"https:\\/\\/tiktok.com\\/@otineliokgb","url":"https:\\/\\/tiktok.com\\/@otineliokgb"},"website":{"name":"https:\\/\\/othnelioportfolio.vercel.app","link":"https:\\/\\/othnelioportfolio.vercel.app","url":"https:\\/\\/othnelioportfolio.vercel.app"}}	f	\N	\N
50	ed996b59-c49a-4b51-b05e-46f8bcfef9bc	Boozz 👾	kengboothnelioraphaelo+1@gmail.com	+228 98221133	$2y$12$0kpZKMaUCyKJbOONpnmv.O871C3SRNsEjJ/ku/AJoPE.AnxCeDd5G	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/logos/ed996b59-c49a-4b51-b05e-46f8bcfef9bc.jpg?v=1795823124	Hédzranawoé	Lomé	0101000000975FAF2E571CF43F3C900A56A1C01840	5e366b97-7fb7-4b94-a546-809f0146333f	active	2026-11-27 23:18:20	2026-11-27 23:45:24	Boutique	\N	\N	\N	\N	\N	\N	\N	100	Togo	IGM6MTQ9	\N	\N	\N	\N	\N	f	\N	\N
46	3dbded5a-ed64-434c-81f3-37921b11d445	MedRest	medard123@gmail.com	+228 97145251	$2y$12$e4Neeeb08KzpWHp9ulLxJOhO7dmnuzvNzTW8h7UBdgBNh1sA.BUPC	\N	\N	\N	Avepozo	0101000000E3C798BB9690F33F9E5E29CB10871840	51f9ad98-429b-4032-a404-e2ec528d4fbd	active	2026-11-26 22:54:10	2026-11-26 22:55:15	Restaurant	\N	\N	\N	\N	\N	\N	\N	100	Togo	2MPC2A2P	\N	\N	\N	\N	\N	f	\N	\N
49	ee5effd3-0b4d-41e1-b766-f2d25208de68	MedShooop	emedardkoudigue@gmail.com	+228 91815302	\N	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/logos/ee5effd3-0b4d-41e1-b766-f2d25208de68.jpg?v=1795823141	Avenue de la Libération, Fréau-Jardin	Lomé	0101000000F1E3D08D5094F33F60B021A553871840	3363ba46-28e0-48fe-8b9b-07094d35bbc5	active	2026-11-27 23:09:30	2026-11-27 23:45:41	Salon de coiffure	\N	\N	\N	\N	\N	google	BagZTZCOLChjpqGgaNIf8gYTczk2	100	Togo	KDNTMBVD	\N	\N	\N	\N	\N	f	\N	\N
47	93438965-83c4-4da7-b626-37747d4a1a18	MedShop	medardkoudigue1@gmail.com	+228 98719001	$2y$12$wfJHut3MOsI7dKP9muWNhuhqdvlKTAEy9XUSdAOVW.w.Ero0T12bK	\N	\N	Rue Mission Tové, Fréau-Jardin	Lomé	010100000025B99675A691F33FE6865222CE861840	3670d61e-3f92-4488-aca0-2ff416374003	active	2026-11-26 23:25:50	2026-11-26 23:33:55	vêtements	\N	\N	\N	\N	\N	\N	\N	100	Togo	EGIWZ49N	\N	\N	\N	\N	\N	f	\N	\N
48	9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3	xxxxxxxxx	elikplimavgus@gmail.com	+228 98742152	\N	\N	http://distract-buffalo-mockup.ngrok-free.dev/storage/logos/9e5e4f25-a1bc-4a32-a9fe-c2e4f8a221e3.jpg?v=1795776880	Anfamé	Lomé	01010000003A9D1A1EB16CF43F4A7B832F4CAE1840	e712055c-8fb1-49a3-bcbc-1c402a393654	active	2026-11-26 23:35:26	2026-11-27 10:54:40	Pharmacie	\N	\N	\N	\N	\N	google	4OjISJXHChYsoHbhn60MkJLHLUW2	100	Togo	GMP9GDLA	\N	\N	\N	\N	\N	f	\N	\N
51	80b2e34f-c059-4302-a111-95031b251c84	nnnnn’	mattmatt081205@gmail.com	+228 99999999	\N	\N	\N	Anfamé	Lomé	0101000000974E907D356CF43FF7178BF040AE1840	ddfb82f5-f8af-4328-b606-eccd4d24550f	active	2026-11-28 10:27:47	2026-11-28 10:28:24	Pâtisserie	\N	\N	\N	\N	\N	google	6BMLMlg61Uhs8NZpSRS9rSps6ti1	100	Togo	WMUR8KT0	\N	\N	\N	\N	\N	f	\N	\N
\.


--
-- Data for Name: reviews; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.reviews (id, client_id, restaurant_id, rating, comment, created_at, updated_at) FROM stdin;
1	4	1	5	frr	2026-09-02 23:20:13	2026-09-02 23:20:13
2	4	1	5	aaaa	2026-09-03 00:39:29	2026-09-03 00:39:29
3	4	1	4	\N	2026-09-03 01:30:15	2026-09-03 01:30:15
4	7	1	1	\N	2026-09-03 10:50:56	2026-09-03 10:50:56
5	4	1	4	\N	2026-09-03 23:30:45	2026-09-03 23:30:45
6	4	38	5	\N	2026-10-06 15:52:15	2026-10-06 15:52:15
7	31	44	5	\N	2026-11-26 16:30:32	2026-11-26 16:30:32
8	31	28	5	\N	2026-11-26 17:20:53	2026-11-26 17:20:53
\.


--
-- Data for Name: reward_notification_logs; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.reward_notification_logs (id, reward_id, channel, status, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: rewards; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.rewards (id, customer_id, title, description, unlocked_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: role_has_permissions; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.role_has_permissions (permission_id, role_id) FROM stdin;
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.roles (id, name, guard_name, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.sessions (id, user_id, ip_address, user_agent, payload, last_activity) FROM stdin;
GO7mRLtEagdIu4d89uNxxLBgMY9Mz5CnfFwFphoL	\N	192.168.1.83	Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36	eyJfdG9rZW4iOiJsNUlmYmNrQmJTUk40MU5DaEFzUHhZc1JMMktjRE9xRkhUYVhPZzJOIiwidXJsIjp7ImludGVuZGVkIjoiaHR0cDpcL1wvMTkyLjE2OC4xLjgzXC9hZG1pblwvcmVzdGF1cmFudHNcLzEifSwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzE5Mi4xNjguMS44M1wvYWRtaW5cL2xvZ2luIiwicm91dGUiOiJmaWxhbWVudC5hZG1pbi5hdXRoLmxvZ2luIn0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=	1790773308
QSRlYFMaZNKsZRl3Oe7OAjgQnWpaj52dYDY8Boz5	\N	192.168.1.68	Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Mobile Safari/537.36	eyJfdG9rZW4iOiJha2dEZURVV2IzNkduaUwyZXFvNkZFbDZtenN0ZkdISmVwa0h3RmZwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzE5Mi4xNjguMS44MyIsInJvdXRlIjpudWxsfSwiX2ZsYXNoIjp7Im9sZCI6W10sIm5ldyI6W119fQ==	1791939354
tv6hZvnJTR9898OVlbPd7fw5H8iEFge4tJOEHKEO	2	192.168.1.83	Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36	eyJfdG9rZW4iOiJBWUxyRnpzdHFvamljVU1JeWw5YnhQY1Q2WE9GVGNPZlp3V3JrQmNXIiwidXJsIjpbXSwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzE5Mi4xNjguMS44M1wvYWRtaW5cL3Jlc3RhdXJhbnRzXC8xIiwicm91dGUiOiJmaWxhbWVudC5hZG1pbi5yZXNvdXJjZXMucmVzdGF1cmFudHMudmlldyJ9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX0sImxvZ2luX3N1cGVyX2FkbWluc181OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjoyLCJwYXNzd29yZF9oYXNoX3N1cGVyX2FkbWlucyI6IjBlOTUzMTEwYTNjNWM1MGM0MjAxYzdkNjk4ZGQyMjk4NjcyZjhlZWY1NWUyMmU1ZjhlMTlmZGQ3M2YzMjEyNWUiLCJmaWxhbWVudCI6W119	1790732091
s3yQBVN0vozJPmifY7Q4hqtZjICokD7oOasxCL03	2	192.168.1.83	Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36	eyJfdG9rZW4iOiJ1MXFPd1o5azNzYk02cTFWYmVQSEp5Umkya1V0ZWtqeXo0T3N5b2pJIiwidXJsIjpbXSwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzE5Mi4xNjguMS44M1wvYWRtaW5cL3Jlc3RhdXJhbnRzXC8zOSIsInJvdXRlIjoiZmlsYW1lbnQuYWRtaW4ucmVzb3VyY2VzLnJlc3RhdXJhbnRzLnZpZXcifSwiX2ZsYXNoIjp7Im9sZCI6W10sIm5ldyI6W119LCJsb2dpbl9zdXBlcl9hZG1pbnNfNTliYTM2YWRkYzJiMmY5NDAxNTgwZjAxNGM3ZjU4ZWE0ZTMwOTg5ZCI6MiwicGFzc3dvcmRfaGFzaF9zdXBlcl9hZG1pbnMiOiIwZTk1MzExMGEzYzVjNTBjNDIwMWM3ZDY5OGRkMjI5ODY3MmY4ZWVmNTVlMjJlNWY4ZTE5ZmRkNzNmMzIxMjVlIn0=	1791312945
\.


--
-- Data for Name: spatial_ref_sys; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.spatial_ref_sys (srid, auth_name, auth_srid, srtext, proj4text) FROM stdin;
\.


--
-- Data for Name: staff_users; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.staff_users (id, restaurant_id, name, email, phone, password, role, is_active, created_at, updated_at) FROM stdin;
1	1	Operateur	operateur@gmail.com	\N	$2y$12$lOCoSQoqXHbt/uMPXNWJROy/mu2ckz2mFkzTyB8d.Tu6arKvaWdXm	operator	t	2026-09-08 11:29:08	2026-09-08 11:29:08
\.


--
-- Data for Name: subscriptions; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.subscriptions (id, restaurant_id, plan_id, status, billing_cycle, starts_at, ends_at, canceled_at, payment_reference, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: super_admins; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.super_admins (id, name, email, password, role, created_at, updated_at) FROM stdin;
1	Super Admin	admin@admin.com	$2y$12$1KTPbuNeBAD2n0pkt1aWYuWaY6nrqxqbDk0dbLMTv0FeBCXgQ7u92	super_admin	2026-09-11 16:25:01	2026-09-11 16:25:01
2	Othnelio	otidumeando@gmail.com	$2y$12$Kgl24ldDfrjvtWwnReKzPe0ZWVtw7Rewu4qv8w4ioudoxJYmZ08XS	super_admin	\N	2026-09-28 15:10:25
3	Admin Test	tinker-test@example.com	$2y$12$CItvqiHIIdgZZONcXpariOvdKGSo6LeZCFDVz3THMyiHK5HstSXM.	admin	2026-09-29 01:39:07	2026-09-29 01:39:07
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: loyalty_user
--

COPY public.users (id, name, email, email_verified_at, password, remember_token, created_at, updated_at, birthday, loyalty_points) FROM stdin;
\.


--
-- Data for Name: geocode_settings; Type: TABLE DATA; Schema: tiger; Owner: loyalty_user
--

COPY tiger.geocode_settings (name, setting, unit, category, short_desc) FROM stdin;
\.


--
-- Data for Name: pagc_gaz; Type: TABLE DATA; Schema: tiger; Owner: loyalty_user
--

COPY tiger.pagc_gaz (id, seq, word, stdword, token, is_custom) FROM stdin;
\.


--
-- Data for Name: pagc_lex; Type: TABLE DATA; Schema: tiger; Owner: loyalty_user
--

COPY tiger.pagc_lex (id, seq, word, stdword, token, is_custom) FROM stdin;
\.


--
-- Data for Name: pagc_rules; Type: TABLE DATA; Schema: tiger; Owner: loyalty_user
--

COPY tiger.pagc_rules (id, rule, is_custom) FROM stdin;
\.


--
-- Data for Name: topology; Type: TABLE DATA; Schema: topology; Owner: loyalty_user
--

COPY topology.topology (id, name, srid, "precision", hasz) FROM stdin;
\.


--
-- Data for Name: layer; Type: TABLE DATA; Schema: topology; Owner: loyalty_user
--

COPY topology.layer (topology_id, layer_id, schema_name, table_name, feature_column, feature_type, level, child_id) FROM stdin;
\.


--
-- Name: action_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.action_logs_id_seq', 1, false);


--
-- Name: advertisements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.advertisements_id_seq', 2, true);


--
-- Name: client_restaurant_geo_optins_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.client_restaurant_geo_optins_id_seq', 5, true);


--
-- Name: clients_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.clients_id_seq', 35, true);


--
-- Name: device_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.device_tokens_id_seq', 120, true);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.failed_jobs_id_seq', 28, true);


--
-- Name: jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.jobs_id_seq', 1, false);


--
-- Name: loyalty_cards_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.loyalty_cards_id_seq', 53, true);


--
-- Name: loyalty_program_tiers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.loyalty_program_tiers_id_seq', 46, true);


--
-- Name: loyalty_programs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.loyalty_programs_id_seq', 39, true);


--
-- Name: loyalty_rewards_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.loyalty_rewards_id_seq', 41, true);


--
-- Name: loyalty_transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.loyalty_transactions_id_seq', 179, true);


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.migrations_id_seq', 69, true);


--
-- Name: notification_campaigns_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.notification_campaigns_id_seq', 187, true);


--
-- Name: notification_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.notification_logs_id_seq', 884, true);


--
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.notifications_id_seq', 821, true);


--
-- Name: payment_transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.payment_transactions_id_seq', 1, false);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.permissions_id_seq', 1, false);


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.personal_access_tokens_id_seq', 362, true);


--
-- Name: plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.plans_id_seq', 1, false);


--
-- Name: referrals_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.referrals_id_seq', 8, true);


--
-- Name: restaurant_affinities_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.restaurant_affinities_id_seq', 1, false);


--
-- Name: restaurants_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.restaurants_id_seq', 51, true);


--
-- Name: reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.reviews_id_seq', 8, true);


--
-- Name: reward_notification_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.reward_notification_logs_id_seq', 1, false);


--
-- Name: rewards_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.rewards_id_seq', 1, false);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.roles_id_seq', 1, false);


--
-- Name: staff_users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.staff_users_id_seq', 1, true);


--
-- Name: subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.subscriptions_id_seq', 1, false);


--
-- Name: super_admins_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.super_admins_id_seq', 3, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: loyalty_user
--

SELECT pg_catalog.setval('public.users_id_seq', 1, false);


--
-- Name: topology_id_seq; Type: SEQUENCE SET; Schema: topology; Owner: loyalty_user
--

SELECT pg_catalog.setval('topology.topology_id_seq', 1, false);


--
-- Name: action_logs action_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.action_logs
    ADD CONSTRAINT action_logs_pkey PRIMARY KEY (id);


--
-- Name: advertisements advertisements_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.advertisements
    ADD CONSTRAINT advertisements_pkey PRIMARY KEY (id);


--
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- Name: client_restaurant_geo_optins client_restaurant_geo_optins_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.client_restaurant_geo_optins
    ADD CONSTRAINT client_restaurant_geo_optins_pkey PRIMARY KEY (id);


--
-- Name: client_restaurant_geo_optins client_restaurant_geo_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.client_restaurant_geo_optins
    ADD CONSTRAINT client_restaurant_geo_unique UNIQUE (client_id, restaurant_id);


--
-- Name: clients clients_email_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_email_unique UNIQUE (email);


--
-- Name: clients clients_oauth_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_oauth_unique UNIQUE (oauth_provider, oauth_id);


--
-- Name: clients clients_phone_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_phone_unique UNIQUE (phone);


--
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (id);


--
-- Name: clients clients_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_uuid_unique UNIQUE (uuid);


--
-- Name: device_tokens device_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.device_tokens
    ADD CONSTRAINT device_tokens_pkey PRIMARY KEY (id);


--
-- Name: device_tokens device_tokens_token_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.device_tokens
    ADD CONSTRAINT device_tokens_token_unique UNIQUE (token);


--
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: loyalty_cards loyalty_cards_card_code_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards
    ADD CONSTRAINT loyalty_cards_card_code_unique UNIQUE (card_code);


--
-- Name: loyalty_cards loyalty_cards_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards
    ADD CONSTRAINT loyalty_cards_pkey PRIMARY KEY (id);


--
-- Name: loyalty_cards loyalty_cards_qr_token_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards
    ADD CONSTRAINT loyalty_cards_qr_token_unique UNIQUE (qr_token);


--
-- Name: loyalty_cards loyalty_cards_referral_code_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards
    ADD CONSTRAINT loyalty_cards_referral_code_unique UNIQUE (referral_code);


--
-- Name: loyalty_cards loyalty_cards_referral_qr_token_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards
    ADD CONSTRAINT loyalty_cards_referral_qr_token_unique UNIQUE (referral_qr_token);


--
-- Name: loyalty_program_tiers loyalty_program_tiers_loyalty_program_id_order_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_program_tiers
    ADD CONSTRAINT loyalty_program_tiers_loyalty_program_id_order_unique UNIQUE (loyalty_program_id, "order");


--
-- Name: loyalty_program_tiers loyalty_program_tiers_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_program_tiers
    ADD CONSTRAINT loyalty_program_tiers_pkey PRIMARY KEY (id);


--
-- Name: loyalty_programs loyalty_programs_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_programs
    ADD CONSTRAINT loyalty_programs_pkey PRIMARY KEY (id);


--
-- Name: loyalty_programs loyalty_programs_restaurant_id_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_programs
    ADD CONSTRAINT loyalty_programs_restaurant_id_unique UNIQUE (restaurant_id);


--
-- Name: loyalty_rewards loyalty_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards
    ADD CONSTRAINT loyalty_rewards_pkey PRIMARY KEY (id);


--
-- Name: loyalty_rewards loyalty_rewards_redeem_token_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards
    ADD CONSTRAINT loyalty_rewards_redeem_token_unique UNIQUE (redeem_token);


--
-- Name: loyalty_transactions loyalty_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: model_has_permissions model_has_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.model_has_permissions
    ADD CONSTRAINT model_has_permissions_pkey PRIMARY KEY (permission_id, model_id, model_type);


--
-- Name: model_has_roles model_has_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.model_has_roles
    ADD CONSTRAINT model_has_roles_pkey PRIMARY KEY (role_id, model_id, model_type);


--
-- Name: notification_campaigns notification_campaigns_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notification_campaigns
    ADD CONSTRAINT notification_campaigns_pkey PRIMARY KEY (id);


--
-- Name: notification_logs notification_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notification_logs
    ADD CONSTRAINT notification_logs_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- Name: payment_transactions payment_transactions_fedapay_transaction_id_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT payment_transactions_fedapay_transaction_id_unique UNIQUE (fedapay_transaction_id);


--
-- Name: payment_transactions payment_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT payment_transactions_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_name_guard_name_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_name_guard_name_unique UNIQUE (name, guard_name);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: personal_access_tokens personal_access_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);


--
-- Name: personal_access_tokens personal_access_tokens_token_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_token_unique UNIQUE (token);


--
-- Name: plans plans_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_pkey PRIMARY KEY (id);


--
-- Name: plans plans_slug_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_slug_unique UNIQUE (slug);


--
-- Name: referrals referrals_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_pkey PRIMARY KEY (id);


--
-- Name: referrals referrals_referred_client_id_restaurant_id_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_referred_client_id_restaurant_id_unique UNIQUE (referred_client_id, restaurant_id);


--
-- Name: restaurant_affinities restaurant_affinities_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurant_affinities
    ADD CONSTRAINT restaurant_affinities_pkey PRIMARY KEY (id);


--
-- Name: restaurants restaurants_email_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurants
    ADD CONSTRAINT restaurants_email_unique UNIQUE (email);


--
-- Name: restaurants restaurants_oauth_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurants
    ADD CONSTRAINT restaurants_oauth_unique UNIQUE (oauth_provider, oauth_id);


--
-- Name: restaurants restaurants_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurants
    ADD CONSTRAINT restaurants_pkey PRIMARY KEY (id);


--
-- Name: restaurants restaurants_qr_token_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurants
    ADD CONSTRAINT restaurants_qr_token_unique UNIQUE (qr_token);


--
-- Name: restaurants restaurants_short_code_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurants
    ADD CONSTRAINT restaurants_short_code_unique UNIQUE (short_code);


--
-- Name: restaurants restaurants_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurants
    ADD CONSTRAINT restaurants_uuid_unique UNIQUE (uuid);


--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);


--
-- Name: reward_notification_logs reward_notification_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.reward_notification_logs
    ADD CONSTRAINT reward_notification_logs_pkey PRIMARY KEY (id);


--
-- Name: rewards rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.rewards
    ADD CONSTRAINT rewards_pkey PRIMARY KEY (id);


--
-- Name: role_has_permissions role_has_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.role_has_permissions
    ADD CONSTRAINT role_has_permissions_pkey PRIMARY KEY (permission_id, role_id);


--
-- Name: roles roles_name_guard_name_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_guard_name_unique UNIQUE (name, guard_name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: staff_users staff_users_email_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.staff_users
    ADD CONSTRAINT staff_users_email_unique UNIQUE (email);


--
-- Name: staff_users staff_users_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.staff_users
    ADD CONSTRAINT staff_users_pkey PRIMARY KEY (id);


--
-- Name: subscriptions subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_pkey PRIMARY KEY (id);


--
-- Name: super_admins super_admins_email_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.super_admins
    ADD CONSTRAINT super_admins_email_unique UNIQUE (email);


--
-- Name: super_admins super_admins_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.super_admins
    ADD CONSTRAINT super_admins_pkey PRIMARY KEY (id);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: cache_expiration_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX cache_expiration_index ON public.cache USING btree (expiration);


--
-- Name: cache_locks_expiration_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX cache_locks_expiration_index ON public.cache_locks USING btree (expiration);


--
-- Name: device_tokens_tokenable_type_tokenable_id_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX device_tokens_tokenable_type_tokenable_id_index ON public.device_tokens USING btree (tokenable_type, tokenable_id);


--
-- Name: failed_jobs_connection_queue_failed_at_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX failed_jobs_connection_queue_failed_at_index ON public.failed_jobs USING btree (connection, queue, failed_at);


--
-- Name: jobs_queue_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX jobs_queue_index ON public.jobs USING btree (queue);


--
-- Name: model_has_permissions_model_id_model_type_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX model_has_permissions_model_id_model_type_index ON public.model_has_permissions USING btree (model_id, model_type);


--
-- Name: model_has_roles_model_id_model_type_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX model_has_roles_model_id_model_type_index ON public.model_has_roles USING btree (model_id, model_type);


--
-- Name: notifications_notifiable_type_notifiable_id_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX notifications_notifiable_type_notifiable_id_index ON public.notifications USING btree (notifiable_type, notifiable_id);


--
-- Name: notifications_notifiable_type_notifiable_id_read_at_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX notifications_notifiable_type_notifiable_id_read_at_index ON public.notifications USING btree (notifiable_type, notifiable_id, read_at);


--
-- Name: personal_access_tokens_expires_at_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX personal_access_tokens_expires_at_index ON public.personal_access_tokens USING btree (expires_at);


--
-- Name: personal_access_tokens_tokenable_type_tokenable_id_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX personal_access_tokens_tokenable_type_tokenable_id_index ON public.personal_access_tokens USING btree (tokenable_type, tokenable_id);


--
-- Name: sessions_last_activity_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX sessions_last_activity_index ON public.sessions USING btree (last_activity);


--
-- Name: sessions_user_id_index; Type: INDEX; Schema: public; Owner: loyalty_user
--

CREATE INDEX sessions_user_id_index ON public.sessions USING btree (user_id);


--
-- Name: action_logs action_logs_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.action_logs
    ADD CONSTRAINT action_logs_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE SET NULL;


--
-- Name: action_logs action_logs_staff_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.action_logs
    ADD CONSTRAINT action_logs_staff_user_id_foreign FOREIGN KEY (staff_user_id) REFERENCES public.staff_users(id) ON DELETE SET NULL;


--
-- Name: client_restaurant_geo_optins client_restaurant_geo_optins_client_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.client_restaurant_geo_optins
    ADD CONSTRAINT client_restaurant_geo_optins_client_id_foreign FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: client_restaurant_geo_optins client_restaurant_geo_optins_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.client_restaurant_geo_optins
    ADD CONSTRAINT client_restaurant_geo_optins_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: loyalty_cards loyalty_cards_client_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards
    ADD CONSTRAINT loyalty_cards_client_id_foreign FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: loyalty_cards loyalty_cards_loyalty_program_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards
    ADD CONSTRAINT loyalty_cards_loyalty_program_id_foreign FOREIGN KEY (loyalty_program_id) REFERENCES public.loyalty_programs(id) ON DELETE CASCADE;


--
-- Name: loyalty_cards loyalty_cards_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_cards
    ADD CONSTRAINT loyalty_cards_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: loyalty_program_tiers loyalty_program_tiers_loyalty_program_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_program_tiers
    ADD CONSTRAINT loyalty_program_tiers_loyalty_program_id_foreign FOREIGN KEY (loyalty_program_id) REFERENCES public.loyalty_programs(id) ON DELETE CASCADE;


--
-- Name: loyalty_programs loyalty_programs_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_programs
    ADD CONSTRAINT loyalty_programs_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: loyalty_rewards loyalty_rewards_canceled_by_staff_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards
    ADD CONSTRAINT loyalty_rewards_canceled_by_staff_user_id_foreign FOREIGN KEY (canceled_by_staff_user_id) REFERENCES public.staff_users(id) ON DELETE SET NULL;


--
-- Name: loyalty_rewards loyalty_rewards_loyalty_card_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards
    ADD CONSTRAINT loyalty_rewards_loyalty_card_id_foreign FOREIGN KEY (loyalty_card_id) REFERENCES public.loyalty_cards(id) ON DELETE SET NULL;


--
-- Name: loyalty_rewards loyalty_rewards_loyalty_transaction_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards
    ADD CONSTRAINT loyalty_rewards_loyalty_transaction_id_foreign FOREIGN KEY (loyalty_transaction_id) REFERENCES public.loyalty_transactions(id) ON DELETE SET NULL;


--
-- Name: loyalty_rewards loyalty_rewards_program_tier_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards
    ADD CONSTRAINT loyalty_rewards_program_tier_id_foreign FOREIGN KEY (program_tier_id) REFERENCES public.loyalty_program_tiers(id) ON DELETE SET NULL;


--
-- Name: loyalty_rewards loyalty_rewards_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards
    ADD CONSTRAINT loyalty_rewards_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: loyalty_rewards loyalty_rewards_used_by_staff_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_rewards
    ADD CONSTRAINT loyalty_rewards_used_by_staff_user_id_foreign FOREIGN KEY (used_by_staff_user_id) REFERENCES public.staff_users(id) ON DELETE SET NULL;


--
-- Name: loyalty_transactions loyalty_transactions_canceled_by_staff_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_canceled_by_staff_user_id_foreign FOREIGN KEY (canceled_by_staff_user_id) REFERENCES public.staff_users(id) ON DELETE SET NULL;


--
-- Name: loyalty_transactions loyalty_transactions_loyalty_card_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_loyalty_card_id_foreign FOREIGN KEY (loyalty_card_id) REFERENCES public.loyalty_cards(id) ON DELETE SET NULL;


--
-- Name: loyalty_transactions loyalty_transactions_staff_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_staff_user_id_foreign FOREIGN KEY (staff_user_id) REFERENCES public.staff_users(id) ON DELETE SET NULL;


--
-- Name: model_has_permissions model_has_permissions_permission_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.model_has_permissions
    ADD CONSTRAINT model_has_permissions_permission_id_foreign FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: model_has_roles model_has_roles_role_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.model_has_roles
    ADD CONSTRAINT model_has_roles_role_id_foreign FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: notification_campaigns notification_campaigns_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notification_campaigns
    ADD CONSTRAINT notification_campaigns_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: notification_logs notification_logs_client_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notification_logs
    ADD CONSTRAINT notification_logs_client_id_foreign FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: notification_logs notification_logs_notification_campaign_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notification_logs
    ADD CONSTRAINT notification_logs_notification_campaign_id_foreign FOREIGN KEY (notification_campaign_id) REFERENCES public.notification_campaigns(id) ON DELETE CASCADE;


--
-- Name: notification_logs notification_logs_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.notification_logs
    ADD CONSTRAINT notification_logs_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: payment_transactions payment_transactions_restaurant_subscription_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT payment_transactions_restaurant_subscription_id_foreign FOREIGN KEY (restaurant_subscription_id) REFERENCES public.subscriptions(id) ON DELETE CASCADE;


--
-- Name: referrals referrals_referred_card_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_referred_card_id_foreign FOREIGN KEY (referred_card_id) REFERENCES public.loyalty_cards(id) ON DELETE CASCADE;


--
-- Name: referrals referrals_referred_client_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_referred_client_id_foreign FOREIGN KEY (referred_client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: referrals referrals_referred_reward_loyalty_reward_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_referred_reward_loyalty_reward_id_foreign FOREIGN KEY (referred_reward_loyalty_reward_id) REFERENCES public.loyalty_rewards(id) ON DELETE SET NULL;


--
-- Name: referrals referrals_referrer_card_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_referrer_card_id_foreign FOREIGN KEY (referrer_card_id) REFERENCES public.loyalty_cards(id) ON DELETE CASCADE;


--
-- Name: referrals referrals_referrer_client_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_referrer_client_id_foreign FOREIGN KEY (referrer_client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: referrals referrals_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: referrals referrals_reward_loyalty_reward_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_reward_loyalty_reward_id_foreign FOREIGN KEY (reward_loyalty_reward_id) REFERENCES public.loyalty_rewards(id) ON DELETE SET NULL;


--
-- Name: restaurant_affinities restaurant_affinities_related_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurant_affinities
    ADD CONSTRAINT restaurant_affinities_related_restaurant_id_foreign FOREIGN KEY (related_restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: restaurant_affinities restaurant_affinities_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurant_affinities
    ADD CONSTRAINT restaurant_affinities_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: restaurants restaurants_plan_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.restaurants
    ADD CONSTRAINT restaurants_plan_id_foreign FOREIGN KEY (plan_id) REFERENCES public.plans(id) ON DELETE SET NULL;


--
-- Name: reviews reviews_client_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_client_id_foreign FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: reviews reviews_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: reward_notification_logs reward_notification_logs_reward_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.reward_notification_logs
    ADD CONSTRAINT reward_notification_logs_reward_id_foreign FOREIGN KEY (reward_id) REFERENCES public.rewards(id) ON DELETE CASCADE;


--
-- Name: rewards rewards_customer_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.rewards
    ADD CONSTRAINT rewards_customer_id_foreign FOREIGN KEY (customer_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: role_has_permissions role_has_permissions_permission_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.role_has_permissions
    ADD CONSTRAINT role_has_permissions_permission_id_foreign FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: role_has_permissions role_has_permissions_role_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.role_has_permissions
    ADD CONSTRAINT role_has_permissions_role_id_foreign FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: staff_users staff_users_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.staff_users
    ADD CONSTRAINT staff_users_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- Name: subscriptions subscriptions_plan_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_plan_id_foreign FOREIGN KEY (plan_id) REFERENCES public.plans(id) ON DELETE SET NULL;


--
-- Name: subscriptions subscriptions_restaurant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: loyalty_user
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_restaurant_id_foreign FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

