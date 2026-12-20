// Magasins: store dimension
let
    Source = Csv.Document(File.Contents("data/Magasins.csv"), [Delimiter=",", Encoding=65001]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers", {{"ID_Magasin", type text}, {"Nom_Magasin", type text}, {"Ville", type text}, {"Region", type text}, {"Responsable", type text}}),
    #"Trimmed Text" = Table.TransformColumns(#"Changed Type", {{"Nom_Magasin", Text.Trim, type text}, {"Region", Text.Trim, type text}})
in
    #"Trimmed Text"
