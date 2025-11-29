{-# LANGUAGE OverloadedStrings #-}

module Main where

import Network.Wai.Handler.Warp
import Servant
import API
import Database
import Handlers

main :: IO ()
main = do
  putStrLn "Iniciando servidor da API de salao..."

  conn <- getConnection
  putStrLn "Conectado ao PostgreSQL!"
  
  initDB conn
  
  putStrLn "Servidor rodando em http://0.0.0.0:8080"
  putStrLn "Acessivel externamente via rede local"
  putStrLn "\nEndpoints disponíveis:"
  putStrLn "  Usuários:"
  putStrLn "    GET    /usuarios           - Lista todos os usuários"
  putStrLn "    POST   /usuarios           - Cria um novo usuário"
  putStrLn "    GET    /usuarios/:id       - Busca usuário por ID"
  putStrLn "    PUT    /usuarios/:id       - Atualiza usuário"
  putStrLn "    DELETE /usuarios/:id       - Deleta usuário"
  putStrLn "    GET    /usuarios/login     - Login com email e senha"
  putStrLn ""
  putStrLn "  Serviços:"
  putStrLn "    GET    /servicos           - Lista todos os serviços"
  putStrLn "    POST   /servicos           - Cria um novo serviço"
  putStrLn "    GET    /servicos/:id       - Busca serviço por ID"
  putStrLn "    PUT    /servicos/:id       - Atualiza serviço"
  putStrLn "    DELETE /servicos/:id       - Deleta serviço"
  putStrLn ""
  putStrLn "  Agendamentos:"
  putStrLn "    GET    /agendamentos       - Lista todos os agendamentos"
  putStrLn "    POST   /agendamentos       - Cria um novo agendamento"
  putStrLn "    GET    /agendamentos/:id   - Busca agendamento por ID"
  putStrLn "    PUT    /agendamentos/:id   - Atualiza agendamento"
  putStrLn "    DELETE /agendamentos/:id   - Deleta agendamento"
  putStrLn ""
  
  runSettings (setHost "0.0.0.0" $ setPort 8080 defaultSettings) $ serve salaoAPI (server conn)
