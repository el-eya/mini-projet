package com.contactly.soap;

import javax.xml.ws.Endpoint;

public class SoapServer {

    public static void main(String[] args) {

        String url = "http://localhost:8081/contactly";

        Endpoint.publish(url, new ContactSoapService());

        System.out.println("SOAP Server started!");
        System.out.println("WSDL: " + url + "?wsdl");
    }
}