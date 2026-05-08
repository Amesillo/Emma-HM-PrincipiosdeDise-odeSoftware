package com.postgres.android_proyect.controllers;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class WebController {

    /**
     * Este método escucha las peticiones a la raíz del dominio
     * y las redirige al index.html generado por Flutter.
     */
    @GetMapping("/")
    public String index() {
        // 'forward' mantiene la URL limpia y busca el archivo en /static/web/
        return "forward:/web/index.html";
    }

    /**
     * Opcional: Si el profesor intenta entrar a /index.html directamente, 
     * esto asegura que también se redirija correctamente.
     */
    @GetMapping("/index.html")
    public String fallback() {
        return "forward:/web/index.html";
    }
}