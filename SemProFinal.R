
library(tidyverse)
library(psych)
library(lavaan)
library(knitr)
library(MASS)
library(GPArotation)
library(gtools)



############################################################
# Function definitions
############################################################

#' Generate simulated item-response data
#'
#' This function generates simulated Likert-scale responses
#' for both component-specific items and SFWB-specific items
#' based on a latent factor model.
#'
#' @param num_obs Integer. Number of observations to generate.
#' @param sigma Matrix. Covariance matrix of latent variables
#'   (factors F and components G jointly).
#' @param lam Matrix. Loading matrix for original items (X).
#' @param gam Matrix. Loading matrix for SFWB-specific items (Y).
#' @param Psi_o Matrix. Diagonal covariance matrix of measurement
#'   error for original items.
#' @param Psi_s Matrix. Diagonal covariance matrix of measurement
#'   error for SFWB-specific items.
#'
#' @return A data.frame of discretized (0–5 Likert scale)
#'   item responses.
#'
gen_data <- function(num_obs, 
                     sigma, 
                     lam, 
                     gam, 
                     psi_o, 
                     psi_s){
  mu <- rep(0, 7)

  Z <- mvrnorm(n=num_obs, mu=mu, Sigma=sigma)
  
  
  # generate original items
  F <- Z[, 1:4]
  epsilon <- mvrnorm(num_obs, mu = rep(0, 12), Sigma = psi_o)
  X <- F %*% t(lam) + epsilon
  
  
  # generate specific items
  G <- Z[, 5:7]
  epsilon <- mvrnorm(num_obs, mu = rep(0, 3), Sigma = psi_s)
  Y <- G %*% t(gam) + epsilon
  
  
  df <- as.data.frame(cbind(X, Y))
  colnames(df) <- c(
    paste0("x", 1:ncol(X)),
    paste0("x", (ncol(X) + 1):(ncol(X) + ncol(Y)))
  )
  for (i in 1:ncol(df)) {
          df[, i] <- scales::rescale(df[, i], c(0, 5))
  }
  df <- df %>% round(0)
return(df)
}


#' Estimate CFA model num_rep times and extract the empirical 
#' distribution of the loadings
#'
#' @param num_rep Integer. Number of replications.
#' @param H0 Character string. lavaan CFA model specification.
#' @param num_obs Integer. Sample size per replication.
#'
#' @return An array of the loadings 
#'
load_rec_dist <- function(num_rep, 
                          H0, 
                          num_obs, 
                          sigma, 
                          lam, 
                          gam, 
                          psi_o, 
                          psi_s){
  lambda_list <- vector("list", num_rep)
  
  for (i in 1:num_rep){
    df <- gen_data(num_obs, sigma, lam, gam, psi_o, psi_s)
    CFA <- lavaan::cfa(H0, df)
    lambda_list[[i]] <- lavaan::lavInspect(CFA, "std")$lambda
  }
  
  lambda_arr <- simplify2array(lambda_list)
  return(lambda_arr)
}



############################################################
# Main analysis
############################################################

# ----------------------------------------------------------
# Parameter specification
# ----------------------------------------------------------

# Covariance matrix of latent variables (F and G)
Sigma <- matrix(c(
  1, 0.4, 0.16, 0.06, 0, 0, 0,
  0.4, 1, 0.4, 0.16, 0, 0.5, 0,
  0.16, 0.4, 1, 0.4, 0.3, 0.4, 0,
  0.06, 0.16, 0.4, 1, 0.5, 0.3, 0.7,
  0, 0, 0.3, 0.5, 1, 0.4, 0.16,
  0, 0.5, 0.4, 0.3, 0.4, 1, 0.4,
  0, 0, 0 ,0.7, 0.16, 0.4, 1
), nrow = 7, byrow = TRUE)

# Loading matrix for original items
Lam <- matrix(c(
  0.6, 0, 0, 0,
  0.7, 0, 0, 0,
  0.4, 0, 0, 0,
  0, 0.5, 0, 0,
  0, 0.54, 0, 0,
  0, 0.72, 0, 0,
  0, 0, 0.47, 0,
  0, 0, 0.8, 0,
  0, 0, 0.4, 0,
  0, 0, 0, 0.2,
  0, 0, 0, 0.5,
  0, 0, 0, 0.67
), nrow = 12, byrow = TRUE)

# Uniqueness components for original items
psi <- c(0.2, 0.3, 0.25, 0.15, 0.2, 0.1, 0.3, 0.25, 0.2, 0.3, 0.15, 0.2)
Psi_o <- diag(psi)

# Loading matrix for SFWB-specific items
Gam <- matrix(c(
  0.7, 0.6, 0.5,
  0.7, 0.5, 0.5,
  0.4, 0.3, 0.5
), nrow = 3, byrow = TRUE)

# Uniqueness components for SFWB-specific items
psi <- c(0.2, 0.15, 0.1)
Psi_s <- diag(psi)


# ----------------------------------------------------------
# CFA model specification
# ----------------------------------------------------------

H0 <-
  "
  F1 =~ x1 + x2 + x3 + x13 + x14 + x15
  F2 =~ x4 + x5 + x6 + x13 + x14 + x15
  F3 =~ x7 + x8 + x9 + x13 + x14 + x15
  F4 =~ x10 + x11 + x12 + x13 + x14 + x15
  "


# ----------------------------------------------------------
# Run simulation
# ----------------------------------------------------------


# Estimate loadings 1000 times and recover their empirical dist.
lambda_arr <- load_rec_dist(1000, H0, 500, Sigma, Lam, Gam, Psi_o, Psi_s)
print(lambda_arr)


