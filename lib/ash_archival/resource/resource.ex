# SPDX-FileCopyrightText: 2022 ash_archival contributors <https://github.com/ash-project/ash_archival/graphs.contributors>
#
# SPDX-License-Identifier: MIT

defmodule AshArchival.Resource do
  def set_datetime_on(dsl_state) do
    attribute = AshArchival.Resource.Info.archive_attribute!(dsl_state)
    {Ash.Resource.Change.SetAttribute, attribute: attribute, value: &DateTime.utc_now/0}
  end


  @archive %Spark.Dsl.Section{
    name: :archive,
    describe: "A section for configuring how archival is configured for a resource.",
    imports: [
      Ash.Expr
    ],
    schema: [
      attribute: [
        type: :atom,
        default: :archived_at,
        doc: "The attribute in which to store the archival flag (the current datetime)."
      ],
      attribute_type: [
        type: :atom,
        default: :utc_datetime_usec,
        doc: "The attribute type."
      ],
      attribute_change: [
        type: :any,
        default: &AshArchival.Resource.set_datetime_on/1,
        doc:
          "The value to set on or expression to apply to the archival attribute when archiving. Can accept a any value accepted by Ash.Resource.Change.Builtins.set_attribute/2, including expressions."
      ],
      attribute_public?: [
        type: :boolean,
        default: false,
        doc: "Whether or not the archive attribute should be public."
      ],
      base_filter?: [
        type: :atom,
        default: false,
        doc: "Whether or not a base filter exists that applies the `is_nil(archived_at)` rule."
      ],
      exclude_read_actions: [
        type: {:wrap_list, :atom},
        default: [],
        doc: """
        A read action or actions that should show archived items. They will not get the automatic `is_nil(archived_at)` filter.
        """
      ],
      exclude_upsert_actions: [
        type: {:wrap_list, :atom},
        default: [],
        deprecated:
          "Upserts are handled according to the upsert identity. See the upserts guide for more.",
        doc: """
        This option is deprecated as it no longer has any effect. Upserts are handled according to the upsert identity. See the upserts guide for more.
        """
      ],
      exclude_destroy_actions: [
        type: {:wrap_list, :atom},
        default: [],
        doc: """
        A destroy action or actions that should *not* archive, but instead be left alone. This allows for having a destroy *or* archive pattern.
        """
      ],
      archive_related: [
        type: {:list, :atom},
        default: [],
        doc: """
        A list of relationships that should have all related items archived when this is archived. Notifications are not sent for this operation.
        """
      ],
      archive_related_authorize?: [
        type: :boolean,
        default: true,
        doc:
          "Whether or not to run authorization checks when reading and archiving related records."
      ],
      archive_related_arguments: [
        type:
          {:spark_function_behaviour, AshArchival.ArchiveRelatedArguments,
           {AshArchival.ArchiveRelatedArguments.Function, 2}},
        doc: """
        A function to allow passing along some of the arguments to related resources when archiving them.
        """
      ]
    ]
  }

  @moduledoc """
  Configures a resource to be archived instead of destroyed for all destroy actions.

  For more information, see [the getting started guide](/documentation/tutorials/get-started-with-ash-archival.md)
  """

  use Spark.Dsl.Extension,
    sections: [@archive],
    transformers: [AshArchival.Resource.Transformers.SetupArchival]
end
