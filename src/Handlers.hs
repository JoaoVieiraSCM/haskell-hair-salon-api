{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Handlers where

import Control.Monad.IO.Class (liftIO)
import Control.Exception (catch, SomeException)
import Database.PostgreSQL.Simple
import Servant
import Models
import Database
import API
import Data.Text (Text)

getUsuarios :: Connection -> Handler [Usuario]
getUsuarios conn = liftIO $ query_ conn "SELECT id, nome, email, senha, telefone, tipo, criado_em FROM usuarios"

getUsuario :: Connection -> Int -> Handler Usuario
getUsuario conn uid = do
  usuarios <- liftIO $ query conn "SELECT id, nome, email, senha, telefone, tipo, criado_em FROM usuarios WHERE id = ?" (Only uid)
  case usuarios of
    [] -> throwError err404 { errBody = "Usuário não encontrado" }
    (u:_) -> return u

createUsuario :: Connection -> Usuario -> Handler Usuario
createUsuario conn usuario = do
  result <- liftIO $ (do
    [Only newId] <- query conn 
      "INSERT INTO usuarios (nome, email, senha, telefone, tipo) VALUES (?, ?, ?, ?, ?) RETURNING id"
      (usuarioNome usuario, usuarioEmail usuario, usuarioSenha usuario, usuarioTelefone usuario, usuarioTipo usuario)
    return (Right newId)) `catch` (\(e :: SomeException) -> return (Left e))
  case result of
    Left _ -> throwError err409 { errBody = "Email já cadastrado" }
    Right newId -> getUsuario conn newId

updateUsuario :: Connection -> Int -> Usuario -> Handler Usuario
updateUsuario conn uid usuario = do
  _ <- liftIO $ execute conn
    "UPDATE usuarios SET nome = ?, email = ?, senha = ?, telefone = ?, tipo = ? WHERE id = ?"
    (usuarioNome usuario, usuarioEmail usuario, usuarioSenha usuario, usuarioTelefone usuario, usuarioTipo usuario, uid)
  getUsuario conn uid

deleteUsuario :: Connection -> Int -> Handler NoContent
deleteUsuario conn uid = do
  _ <- liftIO $ execute conn "DELETE FROM usuarios WHERE id = ?" (Only uid)
  return NoContent

loginUsuario :: Connection -> Text -> Text -> Handler Usuario
loginUsuario conn email senha = do
  usuarios <- liftIO $ query conn "SELECT id, nome, email, senha, telefone, tipo, criado_em FROM usuarios WHERE email = ? AND senha = ?" (email, senha)
  case usuarios of
    [] -> throwError err401 { errBody = "Email ou senha incorretos" }
    (u:_) -> return u

getUsuarioPorEmail :: Connection -> Text -> Handler Usuario
getUsuarioPorEmail conn email = do
  usuarios <- liftIO $ query conn "SELECT id, nome, email, senha, telefone, tipo, criado_em FROM usuarios WHERE email = ?" (Only email)
  case usuarios of
    [] -> throwError err404 { errBody = "Usuário não encontrado" }
    (u:_) -> return u

getServicos :: Connection -> Handler [Servico]
getServicos conn = liftIO $ query_ conn 
  "SELECT id, nome, descricao, preco, imagem_base64, criador_id, criado_em FROM servicos"

getServico :: Connection -> Int -> Handler Servico
getServico conn sid = do
  servicos <- liftIO $ query conn 
    "SELECT id, nome, descricao, preco, imagem_base64, criador_id, criado_em FROM servicos WHERE id = ?" 
    (Only sid)
  case servicos of
    [] -> throwError err404 { errBody = "Serviço não encontrado" }
    (s:_) -> return s

createServico :: Connection -> Servico -> Handler Servico
createServico conn servico = do
  [Only newId] <- liftIO $ query conn
    "INSERT INTO servicos (nome, descricao, preco, imagem_base64, criador_id) VALUES (?, ?, ?, ?, ?) RETURNING id"
    (servicoNome servico, servicoDescricao servico, servicoPreco servico, servicoImagem servico, servicoUsuarioId servico)
  getServico conn newId

updateServico :: Connection -> Int -> Servico -> Handler Servico
updateServico conn sid servico = do
  _ <- liftIO $ execute conn
    "UPDATE servicos SET nome = ?, descricao = ?, preco = ?, imagem_base64 = ?, criador_id = ? WHERE id = ?"
    (servicoNome servico, servicoDescricao servico,
     servicoPreco servico, servicoImagem servico, servicoUsuarioId servico, sid)
  getServico conn sid

deleteServico :: Connection -> Int -> Handler NoContent
deleteServico conn sid = do
  _ <- liftIO $ execute conn "DELETE FROM servicos WHERE id = ?" (Only sid)
  return NoContent

getAgendamentos :: Connection -> Handler [Agendamento]
getAgendamentos conn = liftIO $ query_ conn
  "SELECT * FROM agendamentos"

getAgendamento :: Connection -> Int -> Handler Agendamento
getAgendamento conn aid = do
  agendamentos <- liftIO $ query conn
    "SELECT * FROM agendamentos WHERE id = ?"
    (Only aid)
  case agendamentos of
    [] -> throwError err404 { errBody = "Agendamento não encontrado" }
    (a:_) -> return a

createAgendamento :: Connection -> Agendamento -> Handler Agendamento
createAgendamento conn agendamento = do
  [Only newId] <- liftIO $ query conn
    "INSERT INTO agendamentos (cliente_id, usuario_id, servico_id, data_hora, status, observacoes) VALUES (?, ?, ?, ?, ?, ?) RETURNING id"
    (agendamentoClienteId agendamento, agendamentoUsuarioId agendamento, 
     agendamentoServicoId agendamento, agendamentoDataHora agendamento,
     agendamentoStatus agendamento, agendamentoObservacoes agendamento)
  getAgendamento conn newId

updateAgendamento :: Connection -> Int -> Agendamento -> Handler Agendamento
updateAgendamento conn aid agendamento = do
  _ <- liftIO $ execute conn
    "UPDATE agendamentos SET cliente_id = ?, usuario_id = ?, servico_id = ?, data_hora = ?, status = ?, observacoes = ? WHERE id = ?"
    (agendamentoClienteId agendamento, agendamentoUsuarioId agendamento,
     agendamentoServicoId agendamento, agendamentoDataHora agendamento,
     agendamentoStatus agendamento, agendamentoObservacoes agendamento, aid)
  getAgendamento conn aid

deleteAgendamento :: Connection -> Int -> Handler NoContent
deleteAgendamento conn aid = do
  _ <- liftIO $ execute conn "DELETE FROM agendamentos WHERE id = ?" (Only aid)
  return NoContent

server :: Connection -> Server SalaoAPI
server conn = 
       getUsuarios conn
  :<|> createUsuario conn
  :<|> getUsuario conn
  :<|> updateUsuario conn
  :<|> deleteUsuario conn
  :<|> loginUsuario conn
  :<|> getUsuarioPorEmail conn
  
  :<|> getServicos conn
  :<|> createServico conn
  :<|> getServico conn
  :<|> updateServico conn
  :<|> deleteServico conn
  
  :<|> getAgendamentos conn
  :<|> createAgendamento conn
  :<|> getAgendamento conn
  :<|> updateAgendamento conn
  :<|> deleteAgendamento conn
