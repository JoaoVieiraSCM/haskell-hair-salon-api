{-# LANGUAGE DataKinds #-}
{-# LANGUAGE TypeOperators #-}

module API where

import Data.Proxy
import Data.Text (Text)
import Servant
import Models

type SalaoAPI = 
       "usuarios" :> Get '[JSON] [Usuario]
  :<|> "usuarios" :> ReqBody '[JSON] Usuario :> Post '[JSON] Usuario
  :<|> "usuarios" :> Capture "id" Int :> Get '[JSON] Usuario
  :<|> "usuarios" :> Capture "id" Int :> ReqBody '[JSON] Usuario :> Put '[JSON] Usuario
  :<|> "usuarios" :> Capture "id" Int :> Delete '[JSON] NoContent
  :<|> "usuarios" :> "login" :> QueryParam' '[Required] "email" Text :> QueryParam' '[Required] "senha" Text :> Get '[JSON] Usuario
  :<|> "usuarios" :> "email" :> QueryParam' '[Required] "email" Text :> Get '[JSON] Usuario
  
  :<|> "servicos" :> Get '[JSON] [Servico]
  :<|> "servicos" :> ReqBody '[JSON] Servico :> Post '[JSON] Servico
  :<|> "servicos" :> Capture "id" Int :> Get '[JSON] Servico
  :<|> "servicos" :> Capture "id" Int :> ReqBody '[JSON] Servico :> Put '[JSON] Servico
  :<|> "servicos" :> Capture "id" Int :> Delete '[JSON] NoContent
  
  :<|> "agendamentos" :> Get '[JSON] [Agendamento]
  :<|> "agendamentos" :> ReqBody '[JSON] Agendamento :> Post '[JSON] Agendamento
  :<|> "agendamentos" :> Capture "id" Int :> Get '[JSON] Agendamento
  :<|> "agendamentos" :> Capture "id" Int :> ReqBody '[JSON] Agendamento :> Put '[JSON] Agendamento
  :<|> "agendamentos" :> Capture "id" Int :> Delete '[JSON] NoContent

salaoAPI :: Proxy SalaoAPI
salaoAPI = Proxy