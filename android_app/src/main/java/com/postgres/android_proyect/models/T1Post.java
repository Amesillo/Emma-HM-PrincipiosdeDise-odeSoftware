package com.postgres.android_proyect.models;

import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import com.fasterxml.jackson.annotation.JsonIgnore;

@Entity
@Table(name = "t1_posts")
public class T1Post {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank
    @Size(max = 100)
    private String nombre;

    @NotBlank
    private String fecha;

    @NotBlank
    @Size(max = 500)
    private String descripcion;

    @Column(length = 1000)
    private String caracteristicas;

    @Column(name = "url_photo")
    private String urlPhoto;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    @JsonIgnore
    private User user;

    public T1Post() {}

    public T1Post(String nombre, String fecha, String descripcion,
                         String caracteristicas, String urlPhoto) {
        this.nombre = nombre;
        this.fecha = fecha;
        this.descripcion = descripcion;
        this.caracteristicas = caracteristicas;
        this.urlPhoto = urlPhoto;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getFecha() { return fecha; }
    public void setFecha(String fecha) { this.fecha = fecha; }

    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }

    public String getCaracteristicas() { return caracteristicas; }
    public void setCaracteristicas(String caracteristicas) { this.caracteristicas = caracteristicas; }

    public String getUrlPhoto() { return urlPhoto; }
    public void setUrlPhoto(String urlPhoto) { this.urlPhoto = urlPhoto; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }
}