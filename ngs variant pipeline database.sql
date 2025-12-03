CREATE TABLE samples (
    sample_id SERIAL PRIMARY KEY,
    sample_name VARCHAR(100) UNIQUE NOT NULL,
    organism VARCHAR(100),
    tissue_type VARCHAR(100),
    collection_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

--sequencing files

CREATE TABLE sequencing_files (
    file_id SERIAL PRIMARY KEY,
    sample_id INT REFERENCES samples(sample_id) ON DELETE CASCADE,
    file_path VARCHAR(255),
    file_type VARCHAR(20),    -- FASTQ_R1, FASTQ_R2
    file_size_mb DECIMAL(10,2),
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

--BAM file + alignment metrices
CREATE TABLE alignments (
    alignment_id SERIAL PRIMARY KEY,
    sample_id INT REFERENCES samples(sample_id) ON DELETE CASCADE,
    bam_path VARCHAR(255),
    aligned_reads INT,
    mapped_percentage DECIMAL(5,2),
    mean_coverage DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

--variants--
CREATE TABLE variants (
    variant_id SERIAL PRIMARY KEY,
    sample_id INT REFERENCES samples(sample_id) ON DELETE CASCADE,
    chrom VARCHAR(10),
    position INT,
    ref_allele VARCHAR(500),
    alt_allele VARCHAR(500),
    quality DECIMAL(10,2),
    filter_status VARCHAR(20),
    variant_type VARCHAR(20),   -- SNV / InDel
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
--gene variant
CREATE TABLE gene_annotations (
    annotation_id SERIAL PRIMARY KEY,
    variant_id INT REFERENCES variants(variant_id) ON DELETE CASCADE,
    gene_name VARCHAR(100),
    consequence VARCHAR(100),     -- missense, frameshift, synonymous
    impact VARCHAR(50),           -- HIGH/MODERATE/LOW
    transcript_id VARCHAR(50)
);


--sample data--
INSERT INTO samples (sample_name, organism, tissue_type, collection_date)
VALUES
('S1', 'Homo sapiens', 'Blood', '2025-01-10'),
('S2', 'Homo sapiens', 'Saliva', '2025-01-12');

--sequencing files
INSERT INTO sequencing_files (sample_id, file_path, file_type, file_size_mb)
VALUES
(1, '/data/S1_R1.fastq', 'FASTQ_R1', 520.40),
(1, '/data/S1_R2.fastq', 'FASTQ_R2', 530.22),
(2, '/data/S2_R1.fastq', 'FASTQ_R1', 498.10);

--alignment--
INSERT INTO alignments (sample_id, bam_path, aligned_reads, mapped_percentage, mean_coverage)
VALUES
(1, '/data/S1.bam', 54000000, 99.2, 38.5),
(2, '/data/S2.bam', 47000000, 98.4, 32.1);

--variants
INSERT INTO variants (sample_id, chrom, position, ref_allele, alt_allele, quality, filter_status, variant_type)
VALUES
(1, 'chr1', 123456, 'A', 'G', 98.5, 'PASS', 'SNV'),
(1, 'chr2', 220045, 'CT', 'C', 55.7, 'PASS', 'INDEL'),
(2, 'chr7', 556677, 'T', 'C', 120.1, 'PASS', 'SNV');


--gene annotation
INSERT INTO gene_annotations (variant_id, gene_name, consequence, impact, transcript_id)
VALUES
(1, 'BRCA1', 'missense_variant', 'MODERATE', 'ENST00000357654'),
(2, 'TP53', 'frameshift_variant', 'HIGH', 'ENST00000269305'),
(3, 'CFTR', 'synonymous_variant', 'LOW', 'ENST00000003084');

--queries
-- finding all variants for  sample s1
SELECT s.sample_name, v.*
FROM variants v
JOIN samples s ON v.sample_id = s.sample_id
WHERE s.sample_name = 'S1';
--listing high impact variants
SELECT v.chrom, v.position, g.gene_name, g.impact
FROM variants v
JOIN gene_annotations g ON v.variant_id = g.variant_id
WHERE g.impact = 'HIGH';

--summary of variants per sample
SELECT sample_id, COUNT(*) AS total_variants
FROM variants
GROUP BY sample_id;


--mean coverage vs number of variants
SELECT s.sample_name, a.mean_coverage, COUNT(v.variant_id) AS variant_count
FROM samples s
JOIN alignments a ON s.sample_id = a.sample_id
JOIN variants v ON s.sample_id = v.sample_id
GROUP BY s.sample_name, a.mean_coverage;


