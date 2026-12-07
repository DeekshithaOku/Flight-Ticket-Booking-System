-- Phase III: move Model -> Manufacturer into its own relation.
-- Used only in the separate application database by tools/setup.php.
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM Aircraft GROUP BY Model HAVING COUNT(DISTINCT Manufacturer) > 1) THEN
 RAISE EXCEPTION 'One model has multiple manufacturers; resolve before normalization';
 END IF;
END $$;
CREATE TABLE Aircraft_Model (
 Model VARCHAR(100) PRIMARY KEY,
 Manufacturer VARCHAR(100) NOT NULL
);
INSERT INTO Aircraft_Model SELECT DISTINCT Model, Manufacturer FROM Aircraft;
ALTER TABLE Aircraft ADD CONSTRAINT aircraft_model_fk FOREIGN KEY (Model) REFERENCES Aircraft_Model(Model);
ALTER TABLE Aircraft DROP COLUMN Manufacturer;
