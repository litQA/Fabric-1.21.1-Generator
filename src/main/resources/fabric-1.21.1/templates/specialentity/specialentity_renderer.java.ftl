<#-- @formatter:off -->

package ${package}.client.renderer;

import net.fabricmc.api.EnvType;
import net.fabricmc.api.Environment;

import com.mojang.blaze3d.vertex.PoseStack;

import net.minecraft.client.renderer.MultiBufferSource;
import net.minecraft.client.renderer.entity.BoatRenderer;
import net.minecraft.client.renderer.entity.EntityRenderer;
import net.minecraft.client.renderer.entity.EntityRendererProvider;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.entity.vehicle.Boat;

/**
 * Renders the custom boat with the vanilla boat model while replacing the vanilla texture with the uploaded one.
 */
@Environment(EnvType.CLIENT)
public class ${name}Renderer extends EntityRenderer<${name}Entity> {

	private final BoatRenderer renderer;
	private final ResourceLocation texture;

	public ${name}Renderer(EntityRendererProvider.Context context) {
		super(context);
		this.texture = ResourceLocation.parse("${modid}:textures/<#if data.isBoatChestVariant()>chest_boat<#else>boat</#if>/${registryname}");
		this.renderer = new BoatRenderer(context, <#if data.isBoatChestVariant()>true<#else>false</#if>) {
			@Override public ResourceLocation getTextureLocation(Boat boat) {
				return ${name}Renderer.this.texture;
			}
		};
	}

	@Override public void render(${name}Entity entity, float entityYaw, float partialTicks, PoseStack poseStack,
			MultiBufferSource buffer, int packedLight) {
		this.renderer.render(entity, entityYaw, partialTicks, poseStack, buffer, packedLight);
	}

	@Override public ResourceLocation getTextureLocation(${name}Entity entity) {
		return this.texture;
	}

}
<#-- @formatter:on -->
