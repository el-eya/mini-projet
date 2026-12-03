package com.contactly.soap;

import javax.jws.WebMethod;
import javax.jws.WebParam;
import javax.jws.WebService;
import java.util.regex.Pattern;

@WebService(
        serviceName = "ContactValidationService",
        targetNamespace = "http://soap.contactly.com/"
)
public class ContactSoapService {

    // Numéro tunisien : 8 chiffres
    private static final Pattern PHONE = Pattern.compile("^[0-9]{8}$");

    // Email : partie locale @ domaine avec au moins un point et un TLD
    private static final Pattern EMAIL = Pattern.compile(
            "^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\\.[A-Za-z0-9-]+)*\\.[A-Za-z]{2,}$");

    @WebMethod
    public String validerNumero(@WebParam(name = "numero") String numero) {
        if (numero != null && PHONE.matcher(numero.trim()).matches()) {
            return "Numéro valide";
        }
        return "Numéro invalide";
    }

    @WebMethod
    public String validerEmail(@WebParam(name = "email") String email) {
        if (email != null && EMAIL.matcher(email.trim()).matches()) {
            return "Email valide";
        }
        return "Email invalide";
    }
}
