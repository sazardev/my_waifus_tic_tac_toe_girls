$counter = 70
Get-ChildItem -Filter "Ella_esta_*.jpeg" | ForEach-Object {
    Rename-Item -Path $_.FullName -NewName "sakura_$counter.jpeg"
    $counter++
}