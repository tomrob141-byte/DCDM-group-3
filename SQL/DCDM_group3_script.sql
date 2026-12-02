
-- group3 database: empty tables

CREATE DATABASE IF NOT EXISTS group3;
USE group3;

-- Genes and alleles

CREATE TABLE `mouse_gene` (
  `gene_accession_id` varchar(255) NOT NULL,
  `gene_symbol` varchar(255) NOT NULL,
  PRIMARY KEY (`gene_accession_id`),
  UNIQUE KEY `uq_mouse_gene_symbol` (`gene_symbol`)
);

CREATE TABLE `allele` (
  `allele_symbol` varchar(255) DEFAULT NULL,
  `gene_accession_id` varchar(255) NOT NULL,
  `allele_id` int NOT NULL,
  PRIMARY KEY (`allele_id`),
  KEY `idx_allele_symbol` (`allele_symbol`),
  KEY `fk_allele_mouse_gene` (`gene_accession_id`),
  CONSTRAINT `fk_allele_mouse_gene` FOREIGN KEY (`gene_accession_id`) REFERENCES `mouse_gene` (`gene_accession_id`)
);


-- Lookup tables

CREATE TABLE `strain` (
  `strain_id` int NOT NULL AUTO_INCREMENT,
  `strain_name` varchar(255) NOT NULL,
  PRIMARY KEY (`strain_id`)
);

CREATE TABLE `lifestage` (
  `life_stage_id` int NOT NULL AUTO_INCREMENT,
  `life_stage_name` varchar(255) NOT NULL,
  PRIMARY KEY (`life_stage_id`)
);

CREATE TABLE `tissue` (
  `tissue_id` int NOT NULL AUTO_INCREMENT,
  `tissue_name` varchar(255) NOT NULL,
  PRIMARY KEY (`tissue_id`)
);

CREATE TABLE `expression` (
  `expression_id` int NOT NULL AUTO_INCREMENT,
  `expression_type` varchar(255) NOT NULL,
  PRIMARY KEY (`expression_id`)
);


-- Procedures and parameters

CREATE TABLE `procedure_table` (
  `procedure_id` int NOT NULL,
  `proc_name` varchar(255) NOT NULL,
  `proc_desc` text,
  `isMandatory` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`procedure_id`)
);

CREATE TABLE `parameter_table` (
  `param_name` varchar(255) DEFAULT NULL,
  `param_description` varchar(900) DEFAULT NULL,
  `parameterId` varchar(50) NOT NULL,
  `suffix` varchar(20) DEFAULT NULL,
  `suffix_desc` varchar(255) DEFAULT NULL,
  `group` varchar(255) DEFAULT NULL,
  `procedure_id` int DEFAULT NULL,
  `impcParameterOrigId` int DEFAULT NULL,
  PRIMARY KEY (`parameterId`),
  KEY `procedure_id` (`procedure_id`),
  CONSTRAINT `parameter_table_ibfk_1` FOREIGN KEY (`procedure_id`) REFERENCES `procedure_table` (`procedure_id`)
);

CREATE TABLE `parameter_group_details` (
  `group_id` int NOT NULL AUTO_INCREMENT,
  `group_name` varchar(255) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`group_id`)
);

CREATE TABLE `parameter_groups` (
  `group_id` int NOT NULL,
  `parameterId` varchar(50) NOT NULL,
  PRIMARY KEY (`group_id`,`parameterId`),
  KEY `fk_parameter_groups_parameter` (`parameterId`),
  CONSTRAINT `fk_parameter_groups_details` FOREIGN KEY (`group_id`) REFERENCES `parameter_group_details` (`group_id`),
  CONSTRAINT `fk_parameter_groups_parameter` FOREIGN KEY (`parameterId`) REFERENCES `parameter_table` (`parameterId`)
);


-- Analyses

CREATE TABLE `analysis` (
  `analysis_id` varchar(255) NOT NULL,
  `gene_accession_id` varchar(255) NOT NULL,
  `allele_symbol` varchar(255) DEFAULT NULL,
  `parameter_stable_id` varchar(50) DEFAULT NULL,
  `p_value` double DEFAULT NULL,
  `strain_id` int DEFAULT NULL,
  `life_stage_id` int DEFAULT NULL,
  PRIMARY KEY (`analysis_id`),
  KEY `fk_analysis_mouse_gene` (`gene_accession_id`),
  KEY `fk_analysis_allele` (`allele_symbol`),
  KEY `fk_analysis_strain` (`strain_id`),
  KEY `fk_analysis_lifestage` (`life_stage_id`),
  KEY `fk_analysis_parameter` (`parameter_stable_id`),
  CONSTRAINT `fk_analysis_mouse_gene` FOREIGN KEY (`gene_accession_id`) REFERENCES `mouse_gene` (`gene_accession_id`),
  CONSTRAINT `fk_analysis_strain` FOREIGN KEY (`strain_id`) REFERENCES `strain` (`strain_id`),
  CONSTRAINT `fk_analysis_lifestage` FOREIGN KEY (`life_stage_id`) REFERENCES `lifestage` (`life_stage_id`),
  CONSTRAINT `fk_analysis_parameter` FOREIGN KEY (`parameter_stable_id`) REFERENCES `parameter_table` (`parameterId`)
);

CREATE TABLE `analysis_lacz` (
  `analysis_id` varchar(255) NOT NULL,
  `tissue_id` int NOT NULL,
  `expression_id` int DEFAULT NULL,
  PRIMARY KEY (`analysis_id`,`tissue_id`),
  KEY `fk_lacz_tissue` (`tissue_id`),
  KEY `fk_lacz_expression` (`expression_id`),
  CONSTRAINT `fk_lacz_analysis` FOREIGN KEY (`analysis_id`) REFERENCES `analysis` (`analysis_id`),
  CONSTRAINT `fk_lacz_tissue` FOREIGN KEY (`tissue_id`) REFERENCES `tissue` (`tissue_id`),
  CONSTRAINT `fk_lacz_expression` FOREIGN KEY (`expression_id`) REFERENCES `expression` (`expression_id`)
);


-- Human genes and diseases

CREATE TABLE `human_gene` (
  `HGNC_id` varchar(255) NOT NULL,
  `human_symbol` varchar(255) NOT NULL,
  `human_name` varchar(255) NOT NULL,
  `gene_accession_id` varchar(255) NOT NULL,
  PRIMARY KEY (`HGNC_id`),
  KEY `fk_human_gene_mouse_gene` (`gene_accession_id`),
  CONSTRAINT `fk_human_gene_mouse_gene` FOREIGN KEY (`gene_accession_id`) REFERENCES `mouse_gene` (`gene_accession_id`)
);

CREATE TABLE `disease` (
  `DO_id` varchar(255) NOT NULL,
  `DO_term` varchar(255) NOT NULL,
  PRIMARY KEY (`DO_id`)
);

CREATE TABLE `gene_disease` (
  `HGNC_id` varchar(255) NOT NULL,
  `DOID` varchar(255) NOT NULL,
  PRIMARY KEY (`HGNC_id`,`DOID`),
  KEY `fk_gene_disease_disease` (`DOID`),
  CONSTRAINT `fk_gene_disease_human_gene` FOREIGN KEY (`HGNC_id`) REFERENCES `human_gene` (`HGNC_id`),
  CONSTRAINT `fk_gene_disease_disease` FOREIGN KEY (`DOID`) REFERENCES `disease` (`DO_id`)
);

CREATE TABLE `disease_genotype` (
  `genotype_id` varchar(255) NOT NULL,
  `HGNC_id` varchar(255) NOT NULL,
  `DO_id` varchar(255) NOT NULL,
  PRIMARY KEY (`genotype_id`,`HGNC_id`,`DO_id`),
  KEY `fk_genotype_human_gene` (`HGNC_id`),
  KEY `fk_genotype_disease` (`DO_id`),
  CONSTRAINT `fk_genotype_human_gene` FOREIGN KEY (`HGNC_id`) REFERENCES `human_gene` (`HGNC_id`),
  CONSTRAINT `fk_genotype_disease` FOREIGN KEY (`DO_id`) REFERENCES `disease` (`DO_id`)
);


-- Gene Ontology annotations

CREATE TABLE `gene_ontology` (
  `annotation_id` int NOT NULL,
  `source_db` varchar(255) DEFAULT NULL,
  `protein_accession` varchar(255) NOT NULL,
  `gene_symbol` varchar(255) NOT NULL,
  `relationship_to_GO_terms` varchar(255) NOT NULL,
  `GO_id` varchar(255) NOT NULL,
  `supporting_references` varchar(255) NOT NULL,
  `evidence_supporting_annotation` varchar(255) NOT NULL,
  `additional_evidence` varchar(255) DEFAULT NULL,
  `GO_category` varchar(255) NOT NULL,
  `protein_name` varchar(255) NOT NULL,
  `entity_type` varchar(255) NOT NULL,
  `taxon` int NOT NULL,
  `synonyms` varchar(255) NOT NULL,
  `annotation_date` date NOT NULL,
  `organisation_database_assigning_annotation` varchar(255) NOT NULL,
  `additional_biological_context` varchar(255) DEFAULT NULL,
  `isoform_or_modified_form` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`annotation_id`),
  KEY `fk_gene_ontology_mouse_gene` (`gene_symbol`),
  KEY `idx_gene_ontology_GO_id` (`GO_id`),
  CONSTRAINT `fk_gene_ontology_mouse_gene` FOREIGN KEY (`gene_symbol`) REFERENCES `mouse_gene` (`gene_symbol`)
);
