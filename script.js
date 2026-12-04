const boton = document.getElementById("btnSaludar");
const inputNombre = document.getElementById("nombre");
const mensaje = document.getElementById("mensaje");

boton.addEventListener("click", async () => {
    const nombre = inputNombre.value.trim();

    if (nombre === "") {
        mensaje.textContent = "Por favor, escribe tu nombre primero.";
        return;
    }

    const respuesta = await fetch("/api/saludar", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ nombre: nombre })
    });

    const datos = await respuesta.json();
    mensaje.textContent = datos.mensaje;
});