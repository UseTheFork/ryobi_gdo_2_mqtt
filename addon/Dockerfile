ARG BUILD_FROM                                                                                       
FROM ghcr.io/usethefork/ryobi_gdo_2_mqtt:latest AS ryobi_app                                         
FROM ${BUILD_FROM}                                                                                   
                                                                                                     
COPY addon/run.sh /run.sh                                                                            
RUN chmod a+x /run.sh                                                                                
                                                                                                     
COPY --from=ryobi_app /usr/local/bin/uv /usr/local/bin/uv                                            
COPY --from=ryobi_app /app /app                                                                      
                                                                                                     
ENV PATH="/usr/local/bin:${PATH}"                                                                    
CMD [ "/run.sh" ] 
