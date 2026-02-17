import os
import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt


def parse_screen_files(root_dir):
    all_data = []
    print("Lecture des fichiers en cours...")

    for dirpath, dirnames, filenames in os.walk(root_dir):
        for filename in filenames:
            if filename.endswith('_screen.txt'):
                file_path = os.path.join(dirpath, filename)
                try:
                    # 1. Extraction spécifique de la valeur "No Genomes" (tout à la fin du fichier)
                    hit_no_genome_val = None
                    with open(file_path, 'r') as f:
                        for line in f:
                            if line.startswith('%Hit_no_genomes:'):
                                try:
                                    hit_no_genome_val = float(line.split(':')[1].strip())
                                except ValueError:
                                    pass

                    # 2. Lecture du tableau principal
                    # on utilise on_bad_lines='skip' ou error_bad_lines=False selon la version de pandas
                    # pour ignorer la dernière ligne si elle est mal formatée pour le CSV
                    try:
                        df = pd.read_csv(file_path, sep='\t', skiprows=1, on_bad_lines='skip')
                    except TypeError:
                        # Fallback pour anciennes versions de pandas
                        df = pd.read_csv(file_path, sep='\t', skiprows=1, error_bad_lines=False)

                    # Nettoyage des lignes de résumé (suppression des lignes où %Unmapped n'est pas un nombre)
                    df = df[pd.to_numeric(df['%Unmapped'], errors='coerce').notnull()]

                    # Calcul du % Mapped pour les génomes (100 - %Unmapped)
                    # Note : on fait une copie pour éviter les warnings SettingWithCopy
                    df = df.copy()
                    df['% Mapped'] = 100 - df['%Unmapped'].astype(float)

                    sample_name = filename.replace('_screen.txt', '')
                    df['Sample'] = sample_name

                    # On garde les données des génomes
                    clean_df = df[['Sample', 'Genome', '% Mapped']]

                    # 3. Ajout de la ligne "No Hit" si la valeur a été trouvée
                    if hit_no_genome_val is not None:
                        new_row = pd.DataFrame([{
                            'Sample': sample_name,
                            'Genome': 'No Hit',
                            '% Mapped': hit_no_genome_val
                        }])
                        clean_df = pd.concat([clean_df, new_row], ignore_index=True)

                    all_data.append(clean_df)

                except Exception as e:
                    print(f"Erreur sur {filename}: {e}")
                    pass

    if not all_data:
        return pd.DataFrame()

    return pd.concat(all_data, ignore_index=True)


def plot_violins(df):
    if df.empty:
        print("Aucune donnée trouvée.")
        return

    sns.set_theme(style="whitegrid")
    plt.figure(figsize=(14, 8))

    # Définition de l'ordre d'affichage (Optionnel : mettre No Hit à la fin ou au début)
    # Ici, on laisse l'ordre naturel ou alphabétique géré par seaborn,
    # mais 'No Hit' apparaîtra comme une catégorie distincte.

    ax = sns.violinplot(
        data=df,
        x='Genome',
        y='% Mapped',
        hue='Genome',
        legend=False,
        palette="viridis",
        inner="quart",
        linewidth=1,
        density_norm="width",
        cut=0
    )

    plt.title(f'Distribution du Mapping FastQ Screen (N={df["Sample"].nunique()})', fontsize=18)
    plt.ylabel('Percentage (%)', fontsize=14)  # Label un peu plus générique car inclut "Mapped" et "No Hit"
    plt.xlabel('Category', fontsize=14)
    plt.xticks(rotation=45, ha='right')

    plt.ylim(0, 100)
    plt.tight_layout()

    output_file = 'fastq_screen_summary_violin.png'
    plt.savefig(output_file, dpi=300)
    print(f"Graphique sauvegardé sous : {output_file}")
    plt.show()


if __name__ == "__main__":
    ROOT_DIR = 'results'  # Adaptez ce chemin si nécessaire

    if os.path.exists(ROOT_DIR):
        data = parse_screen_files(ROOT_DIR)
        if not data.empty:
            print(f"Traitement de {data['Sample'].nunique()} échantillons terminé.")
            # Petit aperçu des données pour vérifier
            print("\nAperçu des données extraites (têtes de liste) :")
            print(data.head())
            print(f"\nNombre de points 'No Hit' trouvés : {len(data[data['Genome'] == 'No Hit'])}")

            plot_violins(data)
        else:
            print("Aucun fichier valide trouvé (ou dossier vide).")
    else:
        print(f"Le dossier '{ROOT_DIR}' n'existe pas.")