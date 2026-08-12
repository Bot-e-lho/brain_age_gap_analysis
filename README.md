# brain_age_gap

Repositório com código de projeto que integra processamento de dados de fMRI, pipelines de treinamento de modelos de aprendizado de máquina e rotinas de interpretabilidade (SHAP) para investigar padrões de conectividade associados ao envelhecimento cerebral acelerado e Alzheimer.

O trabalho adota uma abordagem de modelagem normativa: uma ResNet-18 é treinada exclusivamente em sujeitos cognitivamente normais para aprender a trajetória do envelhecimento saudável, sendo posteriormente aplicada a pacientes com doença de Alzheimer para estimar o *brain age gap* (BAG).

## Estrutura

```
preprocessing/
  run_mcflirt.sh      correção de movimento e registro (FSL)
  smoothing.ipynb     suavização espacial (filtro gaussiano, FWHM 6 mm)
  zscore.ipynb        normalização de intensidade por volume
  extraction2D.ipynb  extração da fatia axial central
  plots.ipynb         visualizações do pipeline

model/
  resultadofinal_cv.ipynb       treinamento com validação cruzada (Group K-Fold)
  resultado_final_cv_uns.ipynb  mesma configuração, dados não suavizados
  holdout.ipynb                 comparação com divisão simples
```

## Dados

Este repositório **não contém dados**. As imagens utilizadas provêm da *Alzheimer's Disease Neuroimaging Initiative* (ADNI), cujo Data Use Agreement proíbe a redistribuição de dados em nível de participante por qualquer meio, incluindo dados derivados ou processados.

Por essa razão:

- Nenhum arquivo de imagem, tabela de predições, métrica por sujeito ou peso de modelo é versionado aqui.
- Os caminhos de arquivo nos notebooks são **placeholders** (`SUBJECT_ID`), não identificadores reais.
- Reproduzir os experimentos exige obter os dados diretamente do ADNI mediante solicitação e aceite de DUA próprio, em [adni.loni.usc.edu](https://adni.loni.usc.edu), e ajustar os caminhos nos notebooks conforme a organização local dos arquivos.

Os dados utilizados no estudo original foram baixados em 12 de julho de 2025.

## Ambiente

Os notebooks foram executados no Google Colab, com GPU NVIDIA Tesla T4. As principais dependências são PyTorch, scikit-learn, nilearn, nibabel, SHAP e Optuna. O pré-processamento utiliza FSL (MCFLIRT) e dcm2niix.
