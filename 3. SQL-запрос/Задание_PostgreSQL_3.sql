WITH input_inn AS (
    SELECT DISTINCT inn
    FROM spis_inn
    WHERE inn IS NOT NULL
),
inn_entities AS (
    -- Российские организации:
    SELECT ul.inn, e.id_entity
    FROM wt_ul AS ul
    JOIN wt_entity_egrn AS e
      ON e.id = ul.entity_egrn_id
    JOIN input_inn AS i
      ON i.inn = ul.inn

    UNION

    -- Иностранные организации.
    SELECT io.inn, io.id_entity
    FROM wt_io AS io
    JOIN input_inn AS i
      ON i.inn = io.inn

    UNION

    -- Физические лица.
    SELECT fl.inn, fl.id_entity
    FROM wt_fl AS fl
    JOIN input_inn AS i
      ON i.inn = fl.inn
),
ranked_files AS (
    SELECT
        ie.inn,
        df.tax_unit_code,
        df.state,
        df.id,
        ROW_NUMBER() OVER (
            PARTITION BY ie.inn
            ORDER BY df.id DESC
        ) AS rn
    FROM inn_entities AS ie
    JOIN taxpayer AS tp
      ON tp.egrn_tp_id = ie.id_entity
    JOIN debtor_file AS df
      ON df.taxpayer_id = tp.id
     AND df.drop_date IS NULL
)
SELECT
    rf.inn,
    rf.tax_unit_code,
    rf.state,
    rf.id,
    fs.name
FROM ranked_files AS rf
LEFT JOIN v_file_state AS fs
  ON fs.id = rf.state
WHERE rf.rn = 1
ORDER BY rf.inn;


