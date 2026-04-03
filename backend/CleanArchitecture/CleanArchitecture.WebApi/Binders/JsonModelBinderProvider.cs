using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.AspNetCore.Mvc.ModelBinding.Binders;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.WebApi.Binders
{
    public class JsonModelBinderProvider : IModelBinderProvider
    {
        public IModelBinder? GetBinder(ModelBinderProviderContext context)
        {
            if (context == null) throw new ArgumentNullException(nameof(context));

            // Apply JsonModelBinder only to List<Guid> or other generic lists coming from form-data if needed
            if (context.Metadata.ModelType == typeof(List<Guid>))
            {
                return new BinderTypeModelBinder(typeof(JsonModelBinder));
            }

            return null;
        }
    }
}
