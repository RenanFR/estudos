#!/bin/bash
set -euo pipefail

PERFIL="${PERFIL:-agamatec}"
REGIAO="${REGIAO:-us-east-1}"
FUNCAO="${FUNCAO:-estudos-correcao}"
PAPEL="${PAPEL:-estudos-correcao-papel}"
PASTA="$(cd "$(dirname "$0")" && pwd)"

CONTA=$(aws sts get-caller-identity --profile "$PERFIL" --query Account --output text)

if ! aws ssm get-parameter --name /config/estudos/senha --profile "$PERFIL" --region "$REGIAO" >/dev/null 2>&1; then
  SENHA=$(python3 -c "import secrets;print(secrets.token_urlsafe(12))")
  aws ssm put-parameter \
    --profile "$PERFIL" --region "$REGIAO" \
    --name /config/estudos/senha \
    --value "$SENHA" \
    --type SecureString \
    --description "Senha que o app de estudos envia no cabeçalho x-senha para usar a correção do estudo de caso e a geração de áudio (property estudos.senha)" >/dev/null
  echo "Senha criada. Digite esta senha na tela Correção e áudio do app:"
  echo "$SENHA"
fi

if ! aws iam get-role --role-name "$PAPEL" --profile "$PERFIL" >/dev/null 2>&1; then
  aws iam create-role \
    --profile "$PERFIL" \
    --role-name "$PAPEL" \
    --description "Papel da função que corrige o estudo de caso e gera as gotas de áudio do app de estudos" \
    --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"lambda.amazonaws.com"},"Action":"sts:AssumeRole"}]}' >/dev/null
  aws iam attach-role-policy \
    --profile "$PERFIL" \
    --role-name "$PAPEL" \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
  aws iam put-role-policy \
    --profile "$PERFIL" \
    --role-name "$PAPEL" \
    --policy-name ler-chaves \
    --policy-document "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":[\"ssm:GetParameter\"],\"Resource\":[\"arn:aws:ssm:$REGIAO:$CONTA:parameter/config/estudos/*\",\"arn:aws:ssm:$REGIAO:$CONTA:parameter/config/agamatec/claude/*\",\"arn:aws:ssm:$REGIAO:$CONTA:parameter/config/agamatec/openai/*\"]},{\"Effect\":\"Allow\",\"Action\":[\"kms:Decrypt\"],\"Resource\":\"*\"}]}"
  echo "Papel criado. Esperando a propagação do IAM."
  sleep 15
fi

cd "$PASTA"
rm -f funcao.zip
zip -q funcao.zip lambda_function.py

if aws lambda get-function --function-name "$FUNCAO" --profile "$PERFIL" --region "$REGIAO" >/dev/null 2>&1; then
  aws lambda update-function-code \
    --profile "$PERFIL" --region "$REGIAO" \
    --function-name "$FUNCAO" \
    --zip-file fileb://funcao.zip >/dev/null
else
  aws lambda create-function \
    --profile "$PERFIL" --region "$REGIAO" \
    --function-name "$FUNCAO" \
    --runtime python3.12 \
    --handler lambda_function.lambda_handler \
    --role "arn:aws:iam::$CONTA:role/$PAPEL" \
    --timeout 180 \
    --memory-size 512 \
    --zip-file fileb://funcao.zip >/dev/null

  aws lambda create-function-url-config \
    --profile "$PERFIL" --region "$REGIAO" \
    --function-name "$FUNCAO" \
    --auth-type NONE \
    --cors '{"AllowOrigins":["https://renanfr.github.io","http://localhost:8765"],"AllowMethods":["POST","OPTIONS"],"AllowHeaders":["content-type","x-senha"],"MaxAge":86400}' >/dev/null

  aws lambda add-permission \
    --profile "$PERFIL" --region "$REGIAO" \
    --function-name "$FUNCAO" \
    --statement-id url-publica \
    --action lambda:InvokeFunctionUrl \
    --principal "*" \
    --function-url-auth-type NONE >/dev/null
fi

ENDERECO=$(aws lambda get-function-url-config --function-name "$FUNCAO" --profile "$PERFIL" --region "$REGIAO" --query FunctionUrl --output text)
rm -f funcao.zip
echo "Endereço do serviço, para colar na tela Correção e áudio do app:"
echo "${ENDERECO%/}"
