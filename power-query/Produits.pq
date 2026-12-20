// Produits: product dimension
let
    Source = Csv.Document(File.Contents("data/Produits.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers", {{"ID_Produit", Int64.Type}, {"Nom_Produit", type text}, {"Categorie", type text}, {"Prix_Unitaire", type number}, {"Cout_Unitaire", type number}}),
    #"Trimmed Text" = Table.TransformColumns(#"Changed Type", {{"Nom_Produit", Text.Trim, type text}, {"Categorie", Text.Trim, type text}}),
    #"Added Marge_Unitaire" = Table.AddColumn(#"Trimmed Text", "Marge_Unitaire", each [Prix_Unitaire] - [Cout_Unitaire], type number),
    #"Added Taux_Marge" = Table.AddColumn(#"Added Marge_Unitaire", "Taux_Marge", each ([Marge_Unitaire] / [Prix_Unitaire]) * 100, type number)
in
    #"Added Taux_Marge"
