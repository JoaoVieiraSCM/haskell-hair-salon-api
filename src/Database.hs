{-# LANGUAGE OverloadedStrings #-}

module Database where

import Database.PostgreSQL.Simple
import Data.ByteString (ByteString)

connectionString :: ByteString
connectionString = "host=localhost port=5432 dbname=salaoohana user=postgres password=postgres"

getConnection :: IO Connection
getConnection = connectPostgreSQL connectionString

initDB :: Connection -> IO ()
initDB conn = do
  _ <- execute_ conn $ mconcat
    [ "CREATE TABLE IF NOT EXISTS usuarios ("
    , "  id SERIAL PRIMARY KEY,"
    , "  nome VARCHAR(255) NOT NULL,"
    , "  email VARCHAR(255) UNIQUE NOT NULL,"
    , "  senha VARCHAR(255) NOT NULL,"
    , "  telefone VARCHAR(20) NOT NULL,"
    , "  tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('ADM', 'Gerente', 'funcionario', 'cliente')),"
    , "  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
    , ")"
    ]
  
  _ <- execute_ conn $ mconcat
    [ "CREATE TABLE IF NOT EXISTS servicos ("
    , "  id SERIAL PRIMARY KEY,"
    , "  nome VARCHAR(255) NOT NULL,"
    , "  descricao TEXT,"
    , "  preco DECIMAL(10,2) NOT NULL,"
    , "  imagem_base64 TEXT,"
    , "  criador_id INTEGER REFERENCES usuarios(id),"
    , "  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
    , ")"
    ]
  
  _ <- execute_ conn $ mconcat
    [ "CREATE TABLE IF NOT EXISTS agendamentos ("
    , "  id SERIAL PRIMARY KEY,"
    , "  cliente_id INTEGER REFERENCES usuarios(id),"
    , "  usuario_id INTEGER REFERENCES usuarios(id),"
    , "  servico_id INTEGER REFERENCES servicos(id),"
    , "  data_hora TIMESTAMP NOT NULL,"
    , "  status VARCHAR(20) NOT NULL,"
    , "  observacoes TEXT,"
    , "  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
    , ")"
    ]
  
  putStrLn "Banco de dados inicializado com sucesso!"
