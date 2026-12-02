-- on delete constraints for data integrity
-- on delete restrict to prevent deletion of a parent while it is in use
 
ALTER TABLE allele DROP FOREIGN KEY fk_allele_mouse_gene;
ALTER TABLE allele ADD CONSTRAINT fk_allele_mouse_gene
  FOREIGN KEY (gene_accession_id) REFERENCES mouse_gene (gene_accession_id)
  ON DELETE RESTRICT;

ALTER TABLE analysis DROP FOREIGN KEY fk_analysis_mouse_gene;
ALTER TABLE analysis ADD CONSTRAINT fk_analysis_mouse_gene
  FOREIGN KEY (gene_accession_id) REFERENCES mouse_gene (gene_accession_id)
  ON DELETE RESTRICT;

ALTER TABLE human_gene DROP FOREIGN KEY fk_human_gene_mouse_gene;
ALTER TABLE human_gene ADD CONSTRAINT fk_human_gene_mouse_gene
  FOREIGN KEY (gene_accession_id) REFERENCES mouse_gene (gene_accession_id)
  ON DELETE RESTRICT;

ALTER TABLE analysis_lacz DROP FOREIGN KEY fk_lacz_tissue;
ALTER TABLE analysis_lacz ADD CONSTRAINT fk_lacz_tissue
  FOREIGN KEY (tissue_id) REFERENCES tissue (tissue_id)
  ON DELETE RESTRICT;

ALTER TABLE parameter_groups DROP FOREIGN KEY fk_parameter_groups_details;
ALTER TABLE parameter_groups ADD CONSTRAINT fk_parameter_groups_details
  FOREIGN KEY (group_id) REFERENCES parameter_group_details (group_id)
  ON DELETE RESTRICT;

-- Cascade to delete child if parent is deleted

ALTER TABLE analysis_lacz DROP FOREIGN KEY fk_lacz_analysis;
ALTER TABLE analysis_lacz ADD CONSTRAINT fk_lacz_analysis
  FOREIGN KEY (analysis_id) REFERENCES analysis (analysis_id)
  ON DELETE CASCADE;

ALTER TABLE parameter_groups DROP FOREIGN KEY fk_parameter_groups_parameter;
ALTER TABLE parameter_groups ADD CONSTRAINT fk_parameter_groups_parameter
  FOREIGN KEY (parameterId) REFERENCES parameter_table (parameterId)
  ON DELETE CASCADE;

ALTER TABLE gene_disease DROP FOREIGN KEY fk_gene_disease_human_gene;
ALTER TABLE gene_disease ADD CONSTRAINT fk_gene_disease_human_gene
  FOREIGN KEY (HGNC_id) REFERENCES human_gene (HGNC_id)
  ON DELETE CASCADE;

ALTER TABLE gene_disease DROP FOREIGN KEY fk_gene_disease_disease;
ALTER TABLE gene_disease ADD CONSTRAINT fk_gene_disease_disease
  FOREIGN KEY (DOID) REFERENCES disease (DO_id)
  ON DELETE CASCADE;

ALTER TABLE disease_genotype DROP FOREIGN KEY fk_genotype_human_gene;
ALTER TABLE disease_genotype ADD CONSTRAINT fk_genotype_human_gene
  FOREIGN KEY (HGNC_id) REFERENCES human_gene (HGNC_id)
  ON DELETE CASCADE;

ALTER TABLE disease_genotype DROP FOREIGN KEY fk_genotype_disease;
ALTER TABLE disease_genotype ADD CONSTRAINT fk_genotype_disease
  FOREIGN KEY (DO_id) REFERENCES disease (DO_id)
  ON DELETE CASCADE;

ALTER TABLE gene_ontology DROP FOREIGN KEY fk_gene_ontology_mouse_gene;
ALTER TABLE gene_ontology ADD CONSTRAINT fk_gene_ontology_mouse_gene
  FOREIGN KEY (gene_symbol) REFERENCES mouse_gene (gene_symbol)
  ON DELETE CASCADE;

-- When foreign keys are deleted FK field is set null but the rest of the data is retained

ALTER TABLE parameter_table DROP FOREIGN KEY parameter_table_ibfk_1;
ALTER TABLE parameter_table ADD CONSTRAINT parameter_table_ibfk_1
  FOREIGN KEY (procedure_id) REFERENCES procedure_table (procedure_id)
  ON DELETE SET NULL;

ALTER TABLE analysis DROP FOREIGN KEY fk_analysis_strain;
ALTER TABLE analysis ADD CONSTRAINT fk_analysis_strain
  FOREIGN KEY (strain_id) REFERENCES strain (strain_id)
  ON DELETE SET NULL;

ALTER TABLE analysis DROP FOREIGN KEY fk_analysis_lifestage;
ALTER TABLE analysis ADD CONSTRAINT fk_analysis_lifestage
  FOREIGN KEY (life_stage_id) REFERENCES lifestage (life_stage_id)
  ON DELETE SET NULL;

ALTER TABLE analysis DROP FOREIGN KEY fk_analysis_parameter;
ALTER TABLE analysis ADD CONSTRAINT fk_analysis_parameter
  FOREIGN KEY (parameter_stable_id) REFERENCES parameter_table (parameterId)
  ON DELETE SET NULL;

ALTER TABLE analysis_lacz DROP FOREIGN KEY fk_lacz_expression;
ALTER TABLE analysis_lacz ADD CONSTRAINT fk_lacz_expression
  FOREIGN KEY (expression_id) REFERENCES expression (expression_id)
  ON DELETE SET NULL;
