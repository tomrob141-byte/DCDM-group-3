
-- Queries for the genes Spata24, Map2k2, Ino80b, Got1, Gpsm1

USE group3;

-- The genes themselves
SELECT gene_accession_id, gene_symbol
FROM mouse_gene
WHERE gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
ORDER BY gene_symbol;

-- Alleles of each gene
SELECT g.gene_symbol, a.allele_id, a.allele_symbol
FROM allele a
JOIN mouse_gene g ON g.gene_accession_id = a.gene_accession_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
ORDER BY g.gene_symbol, a.allele_id;

-- All analyses, with parameter, procedure, group, strain and life stage
SELECT g.gene_symbol,
       an.analysis_id,
       an.allele_symbol,
       an.parameter_stable_id,
       p.param_name,
       pr.proc_name,
       p.`group`,
       an.p_value,
       s.strain_name,
       l.life_stage_name
FROM analysis an
JOIN mouse_gene g            ON g.gene_accession_id = an.gene_accession_id
LEFT JOIN parameter_table p  ON p.parameterId = an.parameter_stable_id
LEFT JOIN procedure_table pr ON pr.procedure_id = p.procedure_id
LEFT JOIN strain s           ON s.strain_id = an.strain_id
LEFT JOIN lifestage l        ON l.life_stage_id = an.life_stage_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
ORDER BY g.gene_symbol, an.p_value;

-- Significant results only, p-value below 0.05
SELECT g.gene_symbol, an.analysis_id, p.param_name, p.`group`, an.p_value
FROM analysis an
JOIN mouse_gene g           ON g.gene_accession_id = an.gene_accession_id
LEFT JOIN parameter_table p ON p.parameterId = an.parameter_stable_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
  AND an.p_value < 0.0001
ORDER BY g.gene_symbol, an.p_value;

-- Summary per gene: number of analyses, significant ones, smallest p-value
SELECT g.gene_symbol,
       COUNT(*)                                        AS analyses,
       SUM(CASE WHEN an.p_value < 0.05 THEN 1 ELSE 0 END) AS significant,
       MIN(an.p_value)                                 AS smallest_p_value
FROM analysis an
JOIN mouse_gene g ON g.gene_accession_id = an.gene_accession_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
GROUP BY g.gene_symbol
ORDER BY g.gene_symbol;

-- Number of analyses per parameter group
SELECT g.gene_symbol, p.`group`, COUNT(*) AS analyses
FROM analysis an
JOIN mouse_gene g           ON g.gene_accession_id = an.gene_accession_id
LEFT JOIN parameter_table p ON p.parameterId = an.parameter_stable_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
GROUP BY g.gene_symbol, p.`group`
ORDER BY g.gene_symbol, analyses DESC;

-- LacZ expression per tissue
SELECT g.gene_symbol, an.analysis_id, t.tissue_name, e.expression_type
FROM analysis_lacz lz
JOIN analysis an      ON an.analysis_id = lz.analysis_id
JOIN mouse_gene g     ON g.gene_accession_id = an.gene_accession_id
JOIN tissue t         ON t.tissue_id = lz.tissue_id
LEFT JOIN expression e ON e.expression_id = lz.expression_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
ORDER BY g.gene_symbol, an.analysis_id, t.tissue_id;

-- LacZ summary: in how many analyses each tissue shows expression
SELECT g.gene_symbol, t.tissue_name, COUNT(*) AS analyses_with_expression
FROM analysis_lacz lz
JOIN analysis an  ON an.analysis_id = lz.analysis_id
JOIN mouse_gene g ON g.gene_accession_id = an.gene_accession_id
JOIN tissue t     ON t.tissue_id = lz.tissue_id
JOIN expression e ON e.expression_id = lz.expression_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
  AND e.expression_type = 'expression'
GROUP BY g.gene_symbol, t.tissue_name
ORDER BY g.gene_symbol, analyses_with_expression DESC;

-- Matching human genes
SELECT g.gene_symbol AS mouse_symbol, h.HGNC_id, h.human_symbol, h.human_name
FROM human_gene h
JOIN mouse_gene g ON g.gene_accession_id = h.gene_accession_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
ORDER BY g.gene_symbol;

-- Human diseases linked to these genes
SELECT g.gene_symbol AS mouse_symbol, h.human_symbol, d.DO_id, d.DO_term
FROM gene_disease gd
JOIN human_gene h ON h.HGNC_id = gd.HGNC_id
JOIN mouse_gene g ON g.gene_accession_id = h.gene_accession_id
JOIN disease d    ON d.DO_id = gd.DOID
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
ORDER BY g.gene_symbol, d.DO_term;

-- Mouse genotypes (disease models) for those diseases
SELECT g.gene_symbol AS mouse_symbol, d.DO_term, dg.genotype_id
FROM disease_genotype dg
JOIN human_gene h ON h.HGNC_id = dg.HGNC_id
JOIN mouse_gene g ON g.gene_accession_id = h.gene_accession_id
JOIN disease d    ON d.DO_id = dg.DO_id
WHERE g.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
ORDER BY g.gene_symbol, d.DO_term, dg.genotype_id;

-- Gene Ontology annotations
SELECT o.gene_symbol, o.GO_id, o.GO_category, o.relationship_to_GO_terms,
       o.evidence_supporting_annotation, o.protein_name, o.annotation_date
FROM gene_ontology o
WHERE o.gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
ORDER BY o.gene_symbol, o.GO_category, o.GO_id;

-- Gene Ontology summary (C = cellular component, F = molecular function, P = biological process)
SELECT gene_symbol, GO_category, COUNT(*) AS annotations
FROM gene_ontology
WHERE gene_symbol IN ('Spata24','Map2k2','Ino80b','Got1','Gpsm1')
GROUP BY gene_symbol, GO_category
ORDER BY gene_symbol, GO_category;

select * from gene_ontology t where t.gene_symbol = 'Got1'