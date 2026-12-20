// Clients: customer dimension
let
    Source = Csv.Document(File.Contents("data/Clients.csv"), [Delimiter=",", Encoding=65001]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers", {{"ID_Client", Int64.Type}, {"Nom_Client", type text}, {"Type_Client", type text}, {"Date_Inscription", type date}}),
    #"Trimmed Text" = Table.TransformColumns(#"Changed Type", {{"Nom_Client", Text.Trim, type text}, {"Type_Client", Text.Trim, type text}})
in
    #"Trimmed Text"
