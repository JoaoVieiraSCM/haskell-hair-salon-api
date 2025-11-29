{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}

module Models where

import Data.Aeson
import Data.Char (toLower)
import Data.Scientific (Scientific)
import Data.Text (Text)
import Data.Time (UTCTime, LocalTime)
import GHC.Generics
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToRow
import Database.PostgreSQL.Simple.ToField

data Usuario = Usuario
  { usuarioId :: Maybe Int
  , usuarioNome :: Text
  , usuarioEmail :: Text
  , usuarioSenha :: Text
  , usuarioTelefone :: Text
  , usuarioTipo :: Text
  , usuarioCriadoEm :: Maybe LocalTime
  } deriving (Show, Generic)

instance ToJSON Usuario where
  toJSON (Usuario uid nome email _ telefone tipo criado) = object
    [ "id" .= uid
    , "nome" .= nome
    , "email" .= email
    , "telefone" .= telefone
    , "tipo" .= tipo
    , "criadoEm" .= criado
    ]

instance FromJSON Usuario where
  parseJSON = genericParseJSON defaultOptions { 
    fieldLabelModifier = \s -> let (c:cs) = drop 7 s in toLower c : cs 
  }

instance FromRow Usuario where
  fromRow = Usuario <$> field <*> field <*> field <*> field <*> field <*> field <*> field

instance ToRow Usuario where
  toRow u = [ toField (usuarioNome u)
            , toField (usuarioEmail u)
            , toField (usuarioSenha u)
            , toField (usuarioTelefone u)
            , toField (usuarioTipo u)
            ]


data Servico = Servico
  { servicoId :: Maybe Int
  , servicoNome :: Text
  , servicoDescricao :: Text
  , servicoPreco :: Scientific
  , servicoImagem :: Maybe Text
  , servicoUsuarioId :: Int
  , servicoCriadoEm :: Maybe LocalTime
  } deriving (Show, Generic)

instance ToJSON Servico where
  toJSON = genericToJSON defaultOptions { 
    fieldLabelModifier = \s -> let (c:cs) = drop 7 s in toLower c : cs,
    omitNothingFields = True 
  }

instance FromJSON Servico where
  parseJSON = genericParseJSON defaultOptions { 
    fieldLabelModifier = \s -> let (c:cs) = drop 7 s in toLower c : cs 
  }

instance FromRow Servico where
  fromRow = Servico <$> field <*> field <*> field <*> field <*> field <*> field <*> field

instance ToRow Servico where
  toRow s = [ toField (servicoNome s)
            , toField (servicoDescricao s)
            , toField (servicoPreco s)
            , toField (servicoImagem s)
            , toField (servicoUsuarioId s)
            ]


data Agendamento = Agendamento
  { agendamentoId :: Maybe Int
  , agendamentoClienteId :: Int
  , agendamentoUsuarioId :: Int
  , agendamentoServicoId :: Int
  , agendamentoDataHora :: LocalTime
  , agendamentoStatus :: Text
  , agendamentoObservacoes :: Maybe Text
  , agendamentoCriadoEm :: Maybe LocalTime
  } deriving (Show, Generic)

instance ToJSON Agendamento where
  toJSON = genericToJSON defaultOptions { 
    fieldLabelModifier = \s -> let (c:cs) = drop 11 s in toLower c : cs,
    omitNothingFields = True 
  }

instance FromJSON Agendamento where
  parseJSON = genericParseJSON defaultOptions { 
    fieldLabelModifier = \s -> let (c:cs) = drop 11 s in toLower c : cs 
  }

instance FromRow Agendamento where
  fromRow = Agendamento <$> field <*> field <*> field <*> field 
                        <*> field <*> field <*> field <*> field

instance ToRow Agendamento where
  toRow a = [ toField (agendamentoClienteId a)
            , toField (agendamentoUsuarioId a)
            , toField (agendamentoServicoId a)
            , toField (agendamentoDataHora a)
            , toField (agendamentoStatus a)
            , toField (agendamentoObservacoes a)
            ]
