DELIMITER $$
CREATE TRIGGER `trg_revision_actualiza_estado` AFTER INSERT ON `revisiones` FOR EACH ROW BEGIN
  IF NOT EXISTS (SELECT 1 FROM revisiones r
                 WHERE r.id_arbol = NEW.id_arbol
                   AND (r.fecha_revision > NEW.fecha_revision
                        OR (r.fecha_revision = NEW.fecha_revision AND r.id_revision > NEW.id_revision))) THEN
    UPDATE arboles SET id_estado_actual = NEW.id_estado WHERE id_arbol = NEW.id_arbol;
  END IF;
END$$
DELIMITER ;
