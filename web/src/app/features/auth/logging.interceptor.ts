import { Injectable } from '@angular/core';
import { HttpInterceptor, HttpRequest, HttpHandler, HttpEvent } from '@angular/common/http';
import { Observable } from 'rxjs';
import { tap } from 'rxjs/operators';

@Injectable()
export class LoggingInterceptor implements HttpInterceptor {
  intercept(req: HttpRequest<any>, next: HttpHandler): Observable<HttpEvent<any>> {
    console.log('Outgoing request:', {
      url: req.url,
      method: req.method,
      headers: req.headers.keys().map(key => ({ key, value: req.headers.get(key) })),
      body: req.body
    });
    return next.handle(req).pipe(
      tap(event => {
        if (event.type === 0) { // Sent
          console.log('Request sent');
        }
      })
    );
  }
}