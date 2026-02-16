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
                    df = pd.read_csv(file_path, sep='\t', skiprows=1)
                    # Nettoyage des lignes de résumé
                    df = df[pd.to_numeric(df['%Unmapped'], errors='coerce').notnull()]

                    # Calcul du % Mapped
                    df['% Mapped'] = 100 - df['%Unmapped']

                    sample_name = filename.replace('_screen.txt', '')
                    df['Sample'] = sample_name

                    all_data.append(df[['Sample', 'Genome', '% Mapped']])
                except Exception as e:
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

    # --- CORRECTIONS ---
    ax = sns.violinplot(
        data=df,
        x='Genome',
        y='% Mapped',
        hue='Genome',  # Correction Warning 1: on assigne x à hue
        legend=False,  # Correction Warning 1: on cache la légende redondante
        palette="viridis",
        inner="quart",
        linewidth=1,
        density_norm="width",  # Correction Warning 2: scale -> density_norm
        cut=0  # CORRECTION MAJEURE: Coupe le violon aux limites des données réelles
    )

    plt.title(f'Distribution du Mapping FastQ Screen (N={df["Sample"].nunique()})', fontsize=18)
    plt.ylabel('Reads Mapped (%)', fontsize=14)
    plt.xlabel('Genome', fontsize=14)
    plt.xticks(rotation=45, ha='right')

    # On force l'axe Y strictement entre 0 et 100 (avec une petite marge visuelle si besoin)
    plt.ylim(0, 100)

    plt.tight_layout()

    output_file = 'fastq_screen_summary_violin.png'
    plt.savefig(output_file, dpi=300)
    print(f"Graphique sauvegardé sous : {output_file}")
    plt.show()


if __name__ == "__main__":
    ROOT_DIR = 'results'

    if os.path.exists(ROOT_DIR):
        data = parse_screen_files(ROOT_DIR)
        if not data.empty:
            print(f"Traitement de {data['Sample'].nunique()} échantillons terminé.")
            plot_violins(data)
        else:
            print("Aucun fichier valide trouvé.")
    else:
        print(f"Le dossier '{ROOT_DIR}' n'existe pas.")