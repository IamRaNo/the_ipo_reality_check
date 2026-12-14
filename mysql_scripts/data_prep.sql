-- Active: 1745477253100@@127.0.0.1@3306@ipo_db

show tables;

select * from ipo_cleaned limit 5;

select * from vix_cleaned limit 5;

select * from nifty_cleaned limit 5;

select * from prices_cleaned limit 5;


-- =========================================================================================================
-- Q1. How often, and by how much, do IPOs bought at the listing day close beat the Nifty50 over 1 year?
-- =========================================================================================================

-- --------------------------------------------
-- Q1 - Data Creation
-- --------------------------------------------

create or replace view growth_comparison as(
    with dates as (
    select company,
           min(date) as first_date,
           date_add(min(date), interval 1 year) as next_date
    from prices_cleaned
    group by company
    ),
    target as (
        select dt.company,
            dt.first_date,
            min(pc.date) as date_after_1y
        from dates dt
        join prices_cleaned pc
        on pc.company = dt.company
        and pc.date >= dt.next_date
        group by dt.company, dt.first_date
    )
    select t.company,
        t.first_date as start_dt,
        t.date_after_1y as end_dt,
        f.close as stk_start_close,
        n.close as stk_close,
        round((n.close - f.close) / f.close * 100, 2) as stk_pct,
        nf.close as nf_start_close,
        nl.close as nf_close,
        round((nl.close - nf.close) / nf.close * 100, 2) as nf_pct
    from target t
    join prices_cleaned f
    on f.company = t.company and f.date = t.first_date
    join prices_cleaned n
    on n.company = t.company and n.date = t.date_after_1y
    left join nifty_cleaned nf
    on nf.date = t.first_date
    left join nifty_cleaned nl
    on nl.date = t.date_after_1y
);


------------------------------------------------
-- Created The Data to solve the first question
------------------------------------------------