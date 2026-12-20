// Ventes: fact table (one row = one sale)
let
    Source = Csv.Document(File.Contents("data/Ventes.csv"), [Delimiter=",", Encoding=65001]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Renamed Columns" = Table.RenameColumns(#"Promoted Headers", {{"ID_Vente", "Identifiant Vente"}, {"Date_Vente", "Date de Vente"}, {"Montant_HT", "Montant HT"}}),
    #"Changed Type" = Table.TransformColumnTypes(#"Renamed Columns", {{"Identifiant Vente", Int64.Type}, {"Date de Vente", type date}, {"ID_Produit", Int64.Type}, {"ID_Client", Int64.Type}, {"ID_Magasin", type text}, {"Quantite", Int64.Type}, {"Montant HT", type number}}),
    #"Added Montant TTC" = Table.AddColumn(#"Changed Type", "Montant TTC", each [Montant HT] * 1.2, type number)
in
    #"Added Montant TTC"
